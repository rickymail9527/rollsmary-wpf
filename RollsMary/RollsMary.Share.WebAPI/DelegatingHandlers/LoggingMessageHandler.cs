using Newtonsoft.Json;
using System;
using System.Configuration;
using System.Diagnostics;
using System.Linq;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;
using System.Web;
using ApiHelper = RollsMary.Share.WebAPI.Helper.Utils;

namespace RollsMary.Share.WebAPI.DelegatingHandlers {
    public class LoggingMessageHandler : DelegatingHandler {

        private readonly string _appName, _indexName;

        public LoggingMessageHandler(string appName, string indexName) {
            this._appName = appName;
            this._indexName = indexName;
        }

        protected async override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken) {

            var requestTime = DateTime.UtcNow;
            HttpResponseMessage response = await base.SendAsync(request, cancellationToken);
            var actionName = request.RequestUri.Segments.Last();

            var requestJson = await request.Content.ReadAsStringAsync();
            var unknowObj = JsonConvert.DeserializeObject<dynamic>(requestJson);

            var bUsrId = 0;
            if (!int.TryParse(unknowObj?.bUsrId, out bUsrId) || bUsrId <= 0)
                bUsrId = 0;


            ApiHelper.ElasticLogging(ConfigurationManager.AppSettings["ElasticSearchEndPoint"], _appName, _indexName,
                                     actionName, requestTime, request.Method == HttpMethod.Get ? null : requestJson,
                                     request.Method == HttpMethod.Get ? null : await response.Content.ReadAsStringAsync(),
                                     response.IsSuccessStatusCode ? 200 : 400, bUsrId, HttpContext.Current);

            return response;
        }
    }
}
