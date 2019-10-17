using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.Http;
using System.Web;
using System.Web.Http;

namespace RollsMary.WebAPI.SUN.Models.FileDownload
{
    public class FileDownloadResult : IHttpActionResult
    {
        private MemoryStream _data;
        private string _fileName;
        private HttpRequestMessage httpRequestMessage;
        private HttpResponseMessage httpResponseMessage;
        public FileDownloadResult(MemoryStream data, HttpRequestMessage request, string filename)
        {
            _data = data;
            httpRequestMessage = request;
            _fileName = filename;
        }
        public System.Threading.Tasks.Task<HttpResponseMessage> ExecuteAsync(System.Threading.CancellationToken cancellationToken)
        {
            httpResponseMessage = httpRequestMessage.CreateResponse(HttpStatusCode.OK);
            httpResponseMessage.Content = new StreamContent(_data);
            httpResponseMessage.Content.Headers.ContentDisposition = new System.Net.Http.Headers.ContentDispositionHeaderValue("attachment");
            httpResponseMessage.Content.Headers.ContentDisposition.FileName = _fileName;
            httpResponseMessage.Content.Headers.ContentType = new System.Net.Http.Headers.MediaTypeHeaderValue("application/octet-stream");

            return System.Threading.Tasks.Task.FromResult(httpResponseMessage);
        }
    }
}