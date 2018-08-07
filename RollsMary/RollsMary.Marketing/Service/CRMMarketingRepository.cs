using RollsMary.Marketing.CRMMarketingService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Threading.Tasks;

namespace RollsMary.Marketing.Service {
    public class CRMMarketingRepository : ICRMMarketingRepository {

        private MarketingServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            MarketingServiceClient _client = new MarketingServiceClient(_certBaseBinding, ConnectionSet.CRM_MarketingEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IMarketingService>(_client);
            return _client;
        }



        #region "送禮/特批"
        public GetGiftLstRp GetGiftLst(GetGiftLstRt GetGiftLstRt) {
            GetGiftLstRp _rtn = new GetGiftLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetGiftLst(GetGiftLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetGiftLstRp> GetGiftLstAsync(GetGiftLstRt GetGiftLstRt) {
            GetGiftLstRp _rtn = new GetGiftLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftLstAsync(GetGiftLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetGiftRp GetGift(GetGiftRt GetGiftRt) {
            GetGiftRp _rtn = new GetGiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetGift(GetGiftRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetGiftRp> GetGiftAsync(GetGiftRt pRt) {
            GetGiftRp _rtn = new GetGiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGiftAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBookingRoomByBookingRidRp GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt GetBookingRoomByBookingRidRt) {
            GetBookingRoomByBookingRidRp _rtn = new GetBookingRoomByBookingRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBookingRoomByBookingRid(GetBookingRoomByBookingRidRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public SetGiftRp SetGift(SetGiftRt SetGiftRt) {
            SetGiftRp _rtn = new SetGiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetGift(SetGiftRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }
        public async Task<SetGiftRp> SetGiftAsync(SetGiftRt SetGiftRt) {
            SetGiftRp _rtn = new SetGiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetGiftAsync(SetGiftRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }

        public GetRptGiftRp GetRptGift(GetRptGiftRt pRt) {
            using (var client = CreateClient()) {
                return client.GetRptGift(pRt);
            }
        }
        #endregion


    }
}
