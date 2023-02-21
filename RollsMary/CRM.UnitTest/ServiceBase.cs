using CRM.UnitTest.BaseService;
using CRM.UnitTest.BookingService;
using CRM.UnitTest.MasterService;
using CRM.UnitTest.ShareService;
using System.ServiceModel;

namespace CRM.UnitTest {
    public class ServiceBase : SetEntryAssembly
    {
        protected ShareServiceClient _shareClient = null;
        protected MasterServiceClient _masterClient = null;
        protected BookingServiceClient _bookingClient = null;
        protected BaseServiceClient _baseClient = null;

        public ServiceBase(){}

        public ShareServiceClient ShareClient() {
            if(_shareClient == null) {
                WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
                _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
                _certBaseBinding.Security.Message.EstablishSecurityContext = false;
                Acs.Gz.ServiceModel.CertEncode.CertEncodeValue = ConnectionSet.CertEncode;

                _shareClient = new ShareServiceClient(_certBaseBinding, ConnectionSet.CRM_ShareEndpointAddress);
                Acs.Gz.ServiceModel.Proxy<ShareService.IShareService>.Configure(_shareClient);
            }
            return _shareClient;
            
        }

        public MasterServiceClient MasterClient() {
            if (_masterClient == null) {
                WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
                _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
                _certBaseBinding.Security.Message.EstablishSecurityContext = false;
                Acs.Gz.ServiceModel.CertEncode.CertEncodeValue = ConnectionSet.CertEncode;

                _masterClient = new MasterServiceClient(_certBaseBinding, ConnectionSet.CRM_MasterEndpointAddress);
                Acs.Gz.ServiceModel.Proxy<MasterService.IMasterService>.Configure(_masterClient);
            }
            return _masterClient;
        }


        public BookingServiceClient BookingClient() {
            if (_bookingClient == null) {
                WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
                _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
                _certBaseBinding.Security.Message.EstablishSecurityContext = false;
                Acs.Gz.ServiceModel.CertEncode.CertEncodeValue = ConnectionSet.CertEncode;

                _bookingClient = new BookingServiceClient(_certBaseBinding, ConnectionSet.CRM_BookingEndpointAddress);
                Acs.Gz.ServiceModel.Proxy<BookingService.IBookingService>.Configure(_bookingClient);
            }
            return _bookingClient;
        }

        public BaseServiceClient BaseClient() {
            if (_baseClient == null) {
                WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
                _certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
                _certBaseBinding.Security.Message.EstablishSecurityContext = false;
                Acs.Gz.ServiceModel.CertEncode.CertEncodeValue = ConnectionSet.CertEncode;

                _baseClient = new BaseServiceClient(_certBaseBinding, ConnectionSet.RollsMary_BaseEndpointAddress);
                Acs.Gz.ServiceModel.Proxy<BaseService.IBaseService>.Configure(_baseClient);
            }
            return _baseClient;
        }
    }
}
