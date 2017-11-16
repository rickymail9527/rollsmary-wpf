using CRM.Management.ManagementService;
using RollsMary.Share.Global;
using System;
using System.ServiceModel;
using System.Threading.Tasks;

namespace CRM.Management.Service {
    public class ManagementRepository : IManagementRepository {
        private ManagementServiceClient CreateClient() {
            WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            _certBaseBinding.Security.Message.EstablishSecurityContext = false;
            ManagementServiceClient _client = new ManagementServiceClient(_certBaseBinding, ConnectionSet.CRM_ManagementEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<IManagementService>.Configure(_client);
            return _client;
        }
        
    }
}
