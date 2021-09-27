using CRM.Report.BookingService;
using RollsMary.Share.Global;
using System.ServiceModel;

namespace CRM.Report.Service {
    public class BookingRepository : IBookingRepository {
        private BookingServiceClient CreateClient() {
            WSHttpBinding baseBinding = ConnectionSet.CertBaseBinding;
            baseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            baseBinding.Security.Message.EstablishSecurityContext = false;
            var client = new BookingServiceClient(baseBinding, ConnectionSet.CRM_BookingEndpointAddress);
            Acs.Gz.ServiceModel.Proxy<IBookingService>.Configure(client);
            return client;
        }

        public GetTravelAgencyListRp GetTravelAgencyList() {
            var response = new GetTravelAgencyListRp();
            using (var client = CreateClient()) {
                var request = new GetTravelAgencyListRt() { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang };
                response = client.GetTravelAgencyList(request);
            }

            return response;
        }
    }
}
