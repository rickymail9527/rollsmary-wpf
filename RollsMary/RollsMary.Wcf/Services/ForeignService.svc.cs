using RollsMary.Data.Infos.Foreign;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Foreign;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels;
using RollsMary.Wcf.ResponseModels.Foreign;
using System;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "ForeignService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select ForeignService.svc or ForeignService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class ForeignService : IForeignService {

        public void DoWork() {
        }

        public GetForeignTourLstRp GetForeignTourLst(GetForeignTourLstRt pRt) {
            GetForeignTourLstRp _rp = new GetForeignTourLstRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTourLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignTourByRowIdRp GetForeignTourByRowId(GetByRowIdRt pRt) {
            GetForeignTourByRowIdRp _rp = new GetForeignTourByRowIdRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTourByRowId(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignTourDtlByRIDRp GetForeignTourDtlByRID(GetByRowIdRt pRt) {
            GetForeignTourDtlByRIDRp _rp = new GetForeignTourDtlByRIDRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTourDtlByRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignTourDtlByTourRIDRp GetForeignTourDtlByTourRID(GetByRowIdRt pRt) {
            GetForeignTourDtlByTourRIDRp _rp = new GetForeignTourDtlByTourRIDRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTourDtlByTourRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignGameSiteListRp GetForeignGameSiteList() {
            GetForeignGameSiteListRp _rp = new GetForeignGameSiteListRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignGameSiteList(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignTourByRowIdRp SetForeignTour(SetForeignTourRt pRt) {
            GetForeignTourByRowIdRp _rp = new GetForeignTourByRowIdRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.SetForeignTour(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public SetBaseRp SetForeignTourDtl(SetForeignTourDtlRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            long? pCustomerRid = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.ReturnRowID = _info.SetForeignTourDtl(pRt, ref pCustomerRid, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        #region 海外賭場管理

        public GetForeignGameSiteLstRp GetForeignGameSiteLst(GetForeignGameSiteLstRt pRt) {
            GetForeignGameSiteLstRp _rp = new GetForeignGameSiteLstRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignGameSiteLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignGameSite_ByRowIDRp GetForeignGameSite_ByRowID(GetByRowIdRt pRt) {
            GetForeignGameSite_ByRowIDRp _rp = new GetForeignGameSite_ByRowIDRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignGameSite_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignGameSiteDtl_ByGameSiteRowIDRp GetForeignGameSiteDtl_ByGameSiteRowID(GetByRowIdRt pRt) {
            GetForeignGameSiteDtl_ByGameSiteRowIDRp _rp = new GetForeignGameSiteDtl_ByGameSiteRowIDRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignGameSiteDtl_ByGameSiteRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignGameSiteDtl_ByRowIDRp GetForeignGameSiteDtl_ByRowID(GetByRowIdRt pRt) {
            GetForeignGameSiteDtl_ByRowIDRp _rp = new GetForeignGameSiteDtl_ByRowIDRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignGameSiteDtl_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public SetBaseRp SetForeignGameSite(SetForeignGameSiteRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.ReturnRowIDList = _info.SetForeignGameSite(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public SetBaseRp SetForeignGameSiteDtl(SetForeignGameSiteDtlRt pRt) {
            SetBaseRp _rp = new SetBaseRp();
            string _msg = string.Empty;
            int? _errCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.ReturnRowIDList = _info.SetForeignGameSiteDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        #endregion 海外賭場管理

        #region 海外管理

        public GetForeignTranDtlRp GetForeignTranDtl(GetForeignTranDtlRt pRt) {
            GetForeignTranDtlRp _rp = new GetForeignTranDtlRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTranAgentRp GetForeignTranAgent(GetForeignRt pRt) {
            GetForeignTranAgentRp _rp = new GetForeignTranAgentRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTranDtlInOutRp GetForeignTranDtlInOut(GetForeignRt pRt) {
            GetForeignTranDtlInOutRp _rp = new GetForeignTranDtlInOutRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetBPlayTranDtlInOut(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignSiteCommDrinkRp GetForeignSiteCommDrink(GetForeignSiteCommDrinkRt pRt) {
            GetForeignSiteCommDrinkRp _rp = new GetForeignSiteCommDrinkRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignSiteCommDrink(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTranSettleRp GetForeignTranSettle(GetForeignRt pRt) {
            GetForeignTranSettleRp _rp = new GetForeignTranSettleRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranSettle(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTourByTourNoRp GetForeignTourByTourNo(GetForeignRt pRt) {
            GetForeignTourByTourNoRp _rp = new GetForeignTourByTourNoRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTourByTourNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetForeignSettleRp SetForeignSettle(SetForeignSettleRt pRt) {
            SetForeignSettleRp _rp = new SetForeignSettleRp();
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.SetForeignSettle(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public SetForeignRp SetForeign(SetForeignRt pRt) {
            SetForeignRp _rp = new SetForeignRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.SetForeign(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOU_ForeignRp GetIOU_Foreign(GetIOU_ForeignRt pRt) {
            GetIOU_ForeignRp _rp = new GetIOU_ForeignRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetIOU_Foreign(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetRollTranSMSStatusForeignRp SetRollTranSMSStatusForeign(SetRollTranSMSStatusForeignRt pRt) {
            SetRollTranSMSStatusForeignRp _rp = new SetRollTranSMSStatusForeignRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                ForeignInfo _info = new ForeignInfo();
                _info.SetRollTranSMSStatusForeign(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        #endregion 海外管理

        #region 海外管理v2
        public GetForeignTranDtlRollRp GetForeignTranDtlRoll(GetForeignTranDtlRollRt pRt) {
            GetForeignTranDtlRollRp _rp = new GetForeignTranDtlRollRp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranDtlRoll(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetForeignV2Rp SetForeignV2(SetForeignV2Rt pRt) {
            SetForeignV2Rp _rp = new SetForeignV2Rp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.SetForeignV2(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTranDtl_ByRowIDRp GetForeignTranDtl_ByRowID(GetByRowIdRt pRt) {
            GetForeignTranDtl_ByRowIDRp _rp = new GetForeignTranDtl_ByRowIDRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranDtl_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public SetForeignSettleV2Rp SetForeignSettleV2(SetForeignSettleV2Rt pRt) {
            SetForeignSettleV2Rp _rp = new SetForeignSettleV2Rp();
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.SetForeignSettleV2(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _ErrCode;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignTranDtlV2Rp GetForeignTranDtlV2(GetForeignTranDtlRt pRt) {
            GetForeignTranDtlV2Rp _rp = new GetForeignTranDtlV2Rp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranDtlV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetForeignTranDtl_ByRefNoRp GetForeignTranDtl_ByRefNo(GetForeignTranDtlRt pRt) {
            GetForeignTranDtl_ByRefNoRp _rp = new GetForeignTranDtl_ByRefNoRp();
            string _msg = string.Empty;
            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranDtl_ByRefNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                throw new Exception(_ex.Message);
            }
            return _rp;
        }

        public GetForeignTranSettleV2Rp GetForeignTranSettleV2(GetForeignRt pRt) {
            GetForeignTranSettleV2Rp _rp = new GetForeignTranSettleV2Rp();
            string _msg = String.Empty;

            try {
                ForeignInfo _info = new ForeignInfo();
                _rp.wLst = _info.GetForeignTranSettleV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion 海外管理v2
    }
}