using CRM.Management.ManagementService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;

namespace CRM.Management.Service {
    public class ManagementRepository : IManagementRepository {
        private ManagementServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            ManagementServiceClient _client = new ManagementServiceClient(_certBaseBinding, ConnectionSet.CRM_ManagementEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<IManagementService>.Configure(_client);
            //ManagementServiceClient _client = new ManagementServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IManagementService>(_client);
            return _client;
        }

    }
}
