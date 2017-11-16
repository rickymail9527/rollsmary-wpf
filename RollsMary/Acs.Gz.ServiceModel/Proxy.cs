using System;
using System.Collections.Generic;
using System.Text;
using System.ServiceModel;
using System.ServiceModel.Description;
using System.Security.Cryptography.X509Certificates;
using System.ServiceModel.Configuration;
using System.Configuration;

namespace Acs.Gz.ServiceModel
{
    /// <summary>
    /// Client Proxy configurator
    /// </summary>
    public static class Proxy<T> where T : class
    {
        /// <summary>
        /// Configure the specified client proxy using the certificate file specified in the configuration file
        /// </summary>
        public static void Configure(ClientBase<T> client) {
            EndpointAddress endpointAddress = new EndpointAddress(client.Endpoint.Address.Uri, GetIdentity(), client.Endpoint.Address.Headers);
            //Check if there is a valid configuration section
            Configuration.Section section = Configuration.Section.GetSection();
            if (section == null || section.EndPoints == null)
                return;

            client.Endpoint.Address = endpointAddress;
            client.ClientCredentials.ServiceCertificate.Authentication.CertificateValidationMode = System.ServiceModel.Security.X509CertificateValidationMode.None;
            //Check if there is a valid configuration for this service
            Configuration.EndPointElement element = new Configuration.EndPointElement();            
            X509Certificate2 certificate = element.GetClientCertificate();

            if (certificate != null)
                client.ClientCredentials.ClientCertificate.Certificate = certificate;
        }
        
        private static EndpointIdentity GetIdentity() {
            X509Certificate2Collection supportingCertificates = new X509Certificate2Collection();
            supportingCertificates.Import(Convert.FromBase64String(CertEncode.CertEncodeValue));
            if (supportingCertificates.Count == 0) {
                throw new InvalidOperationException("UnableToLoadCertificateIdentity");
            }
            X509Certificate2 primaryCertificate = supportingCertificates[0];
            supportingCertificates.RemoveAt(0);
            return EndpointIdentity.CreateX509CertificateIdentity(primaryCertificate, supportingCertificates);
        }
    }
}
