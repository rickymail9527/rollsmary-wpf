using System;
using System.Collections.Generic;
using System.Text;
using System.Configuration;

namespace Acs.Gz.ServiceModel.Configuration
{
    /*
     * 
     *  Here a typical configuration:
        <configSections>
            <!-- Add Acs.Gz.serviceModel section handler -->
            <section name="acs.gz.serviceModel" type="Acs.Gz.ServiceModel.Configuration.Section, Acs.Gz.ServiceModel" />
        </configSections>
        ...........................
     
        <!-- Specific Acs.Gz.ServiceModel configuration used to set the client valid certificates and server certificate 
         This is a server configuration -->
        <Acs.Gz.serviceModel>
            <!-- List of service type each with the relative server certificate and client certificate list -->
            <services>
              <add name="MathService" 
                    serverCertificate="App_Data\Server.pfx"
                    clientCertificates="App_Data\Client1.cer, App_Data\Client2.cer"
                    />
            </services>
        </Acs.Gz.serviceModel>

         <!-- Specific Acs.Gz.ServiceModel configuration used to set the client certificate 
         This is a client configuration -->
        <Acs.Gz.serviceModel>
            <!-- List of endPoints each with the relative client certificate to use for authentication  -->
            <endPoints>
              <add contract="IMathService" 
                    clientCertificate="Client.pfx"
                    />
            </endPoints>
        </Acs.Gz.serviceModel>
     * */

    /// <summary>
    /// The Acs.Gz.ServiceModel conficuration section handler.
    /// Contains the list of certificates files to use.
    /// </summary>
    public class Section : ConfigurationSection
    {
        public static Section GetSection()
        {
            Section section =
                (Section)ConfigurationManager.GetSection("acs.gz.serviceModel");

            return section;
        }

        [ConfigurationProperty("services")]
        public ServiceCollection Services
        {
            get { return this["services"] as ServiceCollection; }
        }

        [ConfigurationProperty("endPoints")]
        public EndPointCollection EndPoints
        {
            get { return this["endPoints"] as EndPointCollection; }
        }
    }
}
