using System;
using System.Collections.Generic;
using System.Configuration;
using System.Linq;
using System.Net.Http;
using System.Net.Http.Formatting;
using System.Net.Http.Headers;

namespace RollsMary.WebAPI.Finance {
    public sealed class CryptContentNegotiator : DefaultContentNegotiator {
        public override ContentNegotiationResult Negotiate(Type type, HttpRequestMessage request, IEnumerable<MediaTypeFormatter> formatters) {
            formatters = formatters.ToList(); // Avoid "Possible multiple enumeration". https://www.jetbrains.com/help/resharper/PossibleMultipleEnumeration.html

            // If request content type is CryptMediaTypeFormatter.MediaType, force use CryptMediaTypeFormatter in response.
            if (request?.Content?.Headers?.ContentType?.MediaType == CryptMediaTypeFormatter.MediaType) {
                var cryptMediaTypeFormatter = formatters.OfType<CryptMediaTypeFormatter>().FirstOrDefault();
                if (cryptMediaTypeFormatter != null) {
                    var negotiationResult = new ContentNegotiationResult(cryptMediaTypeFormatter, new MediaTypeHeaderValue(CryptMediaTypeFormatter.MediaType));
                    return negotiationResult;
                }
            }

            // Reject any other request content types if needed.
            var isRejectNonCryptHttpRequest = ConfigurationManager.AppSettings["IsRejectNonCryptHttpRequest"] != "0";
            if (isRejectNonCryptHttpRequest) {
                return null;
            }

            // Negotiate as usual.
            return base.Negotiate(type, request, formatters);
        }
    }
}
