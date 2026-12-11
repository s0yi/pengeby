using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Threading;
using System.Threading.Tasks;

public static class PengebyHttpServer
{
    private const int MaxConcurrentRequests = 16;

    private static readonly Dictionary<string, string> ContentTypes =
        new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
        {
            { ".css", "text/css; charset=utf-8" },
            { ".html", "text/html; charset=utf-8" },
            { ".js", "application/javascript; charset=utf-8" },
            { ".json", "application/json; charset=utf-8" },
            { ".jpg", "image/jpeg" },
            { ".jpeg", "image/jpeg" },
            { ".mp3", "audio/mpeg" },
            { ".mp4", "video/mp4" },
            { ".png", "image/png" },
            { ".svg", "image/svg+xml" },
            { ".wav", "audio/wav" },
            { ".webp", "image/webp" }
        };

    public static void Run(string root, bool openBrowser)
    {
        string fullRoot = Path.GetFullPath(root);
        string rootPrefix = fullRoot.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
        var listener = new HttpListener();
        var requestSlots = new SemaphoreSlim(MaxConcurrentRequests, MaxConcurrentRequests);
        listener.Prefixes.Add("http://localhost:8080/");

        try
        {
            listener.Start();
            Console.WriteLine("Pengeby server ready at http://localhost:8080");
            if (openBrowser)
            {
                Process.Start(new ProcessStartInfo("http://localhost:8080")
                {
                    UseShellExecute = true
                });
            }

            while (listener.IsListening)
            {
                requestSlots.Wait();
                HttpListenerContext context;
                try
                {
                    context = listener.GetContext();
                }
                catch
                {
                    requestSlots.Release();
                    throw;
                }

                try
                {
                    Task.Run(() =>
                    {
                        try
                        {
                            HandleRequest(context, rootPrefix);
                        }
                        finally
                        {
                            requestSlots.Release();
                        }
                    });
                }
                catch
                {
                    requestSlots.Release();
                    context.Response.Close();
                    throw;
                }
            }
        }
        finally
        {
            listener.Close();
            requestSlots.Dispose();
        }
    }

    private static void HandleRequest(HttpListenerContext context, string rootPrefix)
    {
        HttpListenerResponse response = context.Response;
        try
        {
            string method = context.Request.HttpMethod;
            if (method != "GET" && method != "HEAD")
            {
                response.StatusCode = 405;
                response.Headers.Add("Allow", "GET, HEAD");
                return;
            }

            string relativePath = Uri.UnescapeDataString(context.Request.Url.AbsolutePath.TrimStart('/'));
            if (String.IsNullOrWhiteSpace(relativePath))
            {
                relativePath = "index.html";
            }

            string filePath = Path.GetFullPath(Path.Combine(
                rootPrefix,
                relativePath.Replace('/', Path.DirectorySeparatorChar)));
            if (!filePath.StartsWith(rootPrefix, StringComparison.OrdinalIgnoreCase) || !File.Exists(filePath))
            {
                response.StatusCode = 404;
                return;
            }

            string extension = Path.GetExtension(filePath);
            string contentType;
            response.ContentType = ContentTypes.TryGetValue(extension, out contentType)
                ? contentType
                : "application/octet-stream";

            using (var file = File.OpenRead(filePath))
            {
                response.ContentLength64 = file.Length;
                if (method == "GET")
                {
                    file.CopyTo(response.OutputStream);
                }
            }
        }
        catch (Exception exception)
        {
            if (!IsClientDisconnected(exception))
            {
                Console.Error.WriteLine("Request failed: " + exception.Message);
                try
                {
                    response.StatusCode = 500;
                    response.ContentLength64 = 0;
                }
                catch (Exception responseException)
                {
                    Console.Error.WriteLine("Could not send error response: " + responseException.Message);
                }
            }
        }
        finally
        {
            try
            {
                response.Close();
            }
            catch (Exception exception)
            {
                Console.Error.WriteLine("Could not close response: " + exception.Message);
            }
        }
    }

    private static bool IsClientDisconnected(Exception exception)
    {
        while (exception != null)
        {
            var listenerException = exception as HttpListenerException;
            if (listenerException != null &&
                (listenerException.ErrorCode == 64 ||
                 listenerException.ErrorCode == 995 ||
                 listenerException.ErrorCode == 1236))
            {
                return true;
            }

            exception = exception.InnerException;
        }

        return false;
    }
}
