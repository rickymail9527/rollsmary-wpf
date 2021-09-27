using System;
using System.Web.Http.Controllers;

namespace RollsMary.WebAPI.Finance.SystemClass {
    /// <summary>
    /// Specifies that the controller accepts the non-crypt media type formatters.
    /// </summary>
    public sealed class AcceptNonCryptAttribute : Attribute, IControllerConfiguration {
        private readonly bool _isAcceptNonCryptHttpRequest;

        // ******************************************************************************** //

        public AcceptNonCryptAttribute(bool isAcceptNonCryptHttpRequest = true) {
            _isAcceptNonCryptHttpRequest = isAcceptNonCryptHttpRequest;
        }

        public void Initialize(HttpControllerSettings controllerSettings, HttpControllerDescriptor controllerDescriptor) {
            if (_isAcceptNonCryptHttpRequest) {
                WebApiConfig.AddDefaultMediaTypeFormatters(controllerSettings.Formatters);
            }
        }
    }
}
