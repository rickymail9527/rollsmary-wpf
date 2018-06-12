using RollsMary.IISMonitorModel.PlaceService;
using RollsMary.Share;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;

namespace RollsMary.IISMonitorModel.Service {
    public class PlaceRepository : IPlaceRepository {

        private PlaceServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            PlaceServiceClient _client = new PlaceServiceClient(_certBaseBinding, ConnectionSet.PlaceEndpointAddress);
            Utils.ConfigureCustomBinding<IPlaceService>(_client);
            return _client;
        }

        /*
        public void CallSCMZoneDayCutOff(int? pCompNo, string pCageCodeIn) {
            using (var _client = CreateClient()) {
                try {
                    _client.CallSCMZoneDayCutOff(pCompNo, pCageCodeIn);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }
        */

        public SetCustWinLossRp SetCustWinLoss(SetCustWinLossRt pRt) {
            SetCustWinLossRp _rtn = new SetCustWinLossRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCustWinLoss(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetRemarkRp SetRemark(SetRemarkRt pRt) {
            SetRemarkRp _rtn = new SetRemarkRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCapitalRemark(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetCustWinLossStaffRp SetCustWinLossStaff(SetCustWinLossStaffRt pRt) {
            SetCustWinLossStaffRp _rp = new SetCustWinLossStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.SetCustWinLossStaff(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public string UpdateAgentTypeRatio(UpdateAgentTypeRatioRt pRt) {
            string _rtnMsg = string.Empty;
            using (var _client = CreateClient()) {
                try {
                    _rtnMsg = _client.UpdateAgentTypeRatio(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtnMsg;
        }

        public SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt) {
            SetQuickTranRequestWithLoginUsrRp _rtn = new SetQuickTranRequestWithLoginUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetQuickTranRequestWithLoginUsr(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetPlaceShiftRp SetPlaceShift(SetPlaceShiftRt pRt) {
            SetPlaceShiftRp _rtn = new SetPlaceShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPlaceShift(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetPlaceQuitRollTranRp SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt) {
            SetPlaceQuitRollTranRp _rtn = new SetPlaceQuitRollTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPlaceQuitRollTran(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }
    }
}
