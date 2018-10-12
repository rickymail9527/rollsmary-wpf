using RollsMary.Data.Infos.OperateDb;
using RollsMary.Data.RequestModels.OperateDb;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.OperateDb;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "OperateDbService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select OperateDbService.svc or OperateDbService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class OperateDbService : IOperateDbService {

        public GetEnquiryTranLogRp GetEnquiryTranLog(GetEnquiryTranLogRt pRt) {
            GetEnquiryTranLogRp _rp = new GetEnquiryTranLogRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetEnquiryTranLog(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();

            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetOperateCompLstRp GetOperateCompLst(GetOperateCompLstRt pRt) {
            GetOperateCompLstRp _rp = new GetOperateCompLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateCompLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetOperateCompDtlRp GetOperateCompDtl(GetOperateCompDtlRt pRt) {
            GetOperateCompDtlRp _rp = new GetOperateCompDtlRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateCompDtl(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetOperateCompDtlRp GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt) {
            var _rp = new GetOperateCompDtlRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateCompDtlByAgentCodeIn(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateCompCreditRp GetOperateCompCredit(GetOperateCompCreditRt pRt) {
            var _rp = new GetOperateCompCreditRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateCompCredit(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateCompCredit(SetOperateCompCreditRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateCompCredit(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public SetOperateCompRp SetOperateComp(SetOperateCompRt pRt) {
            var _rp = new SetOperateCompRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateComp(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateCompDtl(SetOperateCompDtlRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateCompDtl(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetOperateTranCompLstRp GetOperateTranCompLst(GetOperateTranCompLstRt pRt) {
            var _rp = new GetOperateTranCompLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranCompLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranDtlRp GetOperateTranDtl(GetOperateTranDtlRt pRt) {
            var _rp = new GetOperateTranDtlRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranDtl(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranLstRp GetOperateTranLst(GetOperateTranLstRt pRt) {
            var _rp = new GetOperateTranLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranCountRp GetOperateTranCount(GetOperateTranCountRt pRt) {
            var _rp = new GetOperateTranCountRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wCount = _info.GetOperateTranCount(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetOperateTranIOULstRp GetOperateTranIOULst(GetOperateTranIOULstRt pRt) {
            var _rp = new GetOperateTranIOULstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranIOULst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranDtlPhotoLstRp GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoLstRt pRt) {
            var _rp = new GetOperateTranDtlPhotoLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranDtlPhotoLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranCustHisLstRp GetOperateTranCustHisLst(GetOperateTranCustHisLstRt pRt) {
            var _rp = new GetOperateTranCustHisLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranCustHisLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateTranSettleDtlByOperateTranRIDRp GetOperateTranSettleDtlByOperateTranRID(GetOperateTranSettleDtlByOperateTranRIDRt pRt) {
            var _rp = new GetOperateTranSettleDtlByOperateTranRIDRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranSettleDtlByOperateTranRID(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLookUpByTypeLstRp GetLookUpByTypeLst(GetLookUpByTypeLstRt pRt) {
            var _rp = new GetLookUpByTypeLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetLookUpByTypeLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CheckOperateStatusBeforeSettleRp CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt) {
            var _rp = new CheckOperateStatusBeforeSettleRp();
            string _msg = string.Empty;
            bool? _result = false;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.CheckOperateStatusBeforeSettle(pRt, ref _result, ref _msg);
                _rp.Result = _result;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public EOperateSettleProcessRp EOperateSettleProcess(EOperateSettleProcessRt pRt) {
            var _rp = new EOperateSettleProcessRp();
            string _msg = string.Empty;
            int? _ErrCode = 0;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.EOperateSettleProcess(pRt, ref _ErrCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public GetOperateTranByRefNoRp GetOperateTranByRefNo(GetOperateTranByRefNoRt pRt) {
            var _rp = new GetOperateTranByRefNoRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranByRefNo(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSOperateCustStatusRp GetSMSOperateCustStatus(GetSMSOperateCustStatusRt pRt) {
            GetSMSOperateCustStatusRp _rp = new GetSMSOperateCustStatusRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetSMSOperateCustStatus(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSMSOperateShareTelRp GetSMSOperateShareTelLst(GetSMSOperateShareTelLstRt pRt) {
            GetSMSOperateShareTelRp _rp = new GetSMSOperateShareTelRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetSMSOperateShareTelLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ActionOperateRp ActionOperate(ActionOperateRt pRt) {
            ActionOperateRp _rp = new ActionOperateRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.ActionOperate(pRt, ref _rp.wOpeateTranDtlResult, ref _rp.wDtlRID, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetSMSDtlRp GetSMSDtl(GetSMSDtlRt pRt) {
            GetSMSDtlRp _rp = new GetSMSDtlRp();
            string _msg = String.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetSMSDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSRp GetSMS(GetSMSRt pRt) {
            GetSMSRp _rp = new GetSMSRp();
            string _msg = String.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetSMS(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSMessageLangRp GetSMSMessageLang(GetSMSMessageLangRt pRt) {
            GetSMSMessageLangRp _rp = new GetSMSMessageLangRp();
            string _msg = String.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetSMSMessageLang(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSDtlByIdRp SetSMSDtl(SetSMSDtlRt pRt) {
            GetSMSDtlByIdRp _rtn = new GetSMSDtlByIdRp();
            string _msg = String.Empty;
            int? _errCode = 0;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rtn.wLst = _info.SetSMSDtl(pRt, ref _msg, ref _errCode);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }

            return _rtn;
        }

        public string WriteUserEnquiryLog(RollsMary.Data.RequestModels.WriteUserEnquiryLogRt pRt) {
            string _msg = String.Empty;

            try {
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                return _info.WriteUserEnquiryLog(pRt, ref _msg);
            } catch (Exception _ex) {
                return _ex.Message;
            }
        }

        public GetRollTranDtlByOperateTranDtlRIDRp OP_GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt) {
            var _rp = new GetRollTranDtlByOperateTranDtlRIDRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.OP_GetRollTranDtlByOperateTranDtlRID(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateGameSiteLstRp OP_GetOperateGameSiteLst() {
            var _rp = new GetOperateGameSiteLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.OP_GetOperateGameSiteLst(ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetOperateGameSiteLstRp OP_GetOperateAvailableGameSiteLst(GetOperateAvailableGameSiteLstRt pRt) {
            var _rp = new GetOperateGameSiteLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.OP_GetOperateAvailableGameSiteLst(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public CheckOperateSettleCutOffRp CheckOperateSettleCutOff(CheckOperateSettleCutOffRt pRt) {
            var _rp = new CheckOperateSettleCutOffRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wReturn = _info.CheckOperateSettleCutOff(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wReturn = false;
            }

            return _rp;
        }


        public SetOperateTranDtlPhotoRp SetOperateTranDtlPhoto(SetOperateTranDtlPhotoRt pRt) {
            var _rp = new SetOperateTranDtlPhotoRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.SetOperateTranDtlPhoto(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetOperateTranStaffRp GetOperateTranStaff(GetOperateTranStaffRt pRt) {
            var _rp = new GetOperateTranStaffRp();
            string _msg = string.Empty;
            bool _isInGrp = false;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranStaff(pRt, ref _isInGrp, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.wIsInGrp = _isInGrp;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetOperateTranStaffRp SetOperateTranStaff(SetOperateTranStaffRt pRt) {
            var _rp = new SetOperateTranStaffRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.SetOperateTranStaff(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public OP_GetAllShiftUserRp OP_GetAllShiftUser(Data.WS_OP.OP_GetAllShiftUserRt pRt) {
            var _rp = new OP_GetAllShiftUserRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.OP_GetAllShiftUser(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public OP_GetShiftUser_OperateFollowRp OP_GetShiftUser_OperateFollow(Data.WS_OP.OP_GetShiftUser_OperateFollowRt pRt) {
            var _rp = new OP_GetShiftUser_OperateFollowRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.OP_GetShiftUser_OperateFollow(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetOperateTranSectionRp SetOperateTranSection(SetOperateTranSectionRt pRt) {
            var _rp = new SetOperateTranSectionRp();
            string _msg = string.Empty;
            int? _rtnCode = 0;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wOpeateTranDtlResult = _info.SetOperateTranSection(pRt, ref _rtnCode, ref _msg);

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetOperateTranSeqSectionSiteRp GetOperateTranSeqSectionSite(GetOperateTranSeqSectionSiteRt pRt) {
            var _rp = new GetOperateTranSeqSectionSiteRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranSeqSectionSite(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        #region "營運每日資訊表"
        public GetOperateSMSRp GetOperateSMS(GetOperateSMSRt pRt) {
            var _rp = new GetOperateSMSRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateSMS(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateTranSMS(SetOperateTranSMSRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.msg = _info.SetOperateTranSMS(pRt, ref _errCode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp GenOperateDailySMS(GenOperateDailySMSRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.msg = _info.GenOperateDailySMS(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            ResponseModels.OnlyMsgRp _rp = new ResponseModels.OnlyMsgRp();
            int? pErrCode = 0;
            string _msg = string.Empty;
            try {
                RollsMary.Data.Infos.SMSOperateDb.SMSOperateDbInfo _info = new RollsMary.Data.Infos.SMSOperateDb.SMSOperateDbInfo();
                _rp.msg = _info.SetProcessSMS_Operate(pRt, ref pErrCode, ref _msg);

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        #endregion

        #region 營運確認
        public GetOperateTranDtl_PLACERp GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt) {
            GetOperateTranDtl_PLACERp _rp = new GetOperateTranDtl_PLACERp();
            string _msg = String.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranDtl_PLACE(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public SetProcessOperatingApprovalRp SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt) {
            SetProcessOperatingApprovalRp _rp = new SetProcessOperatingApprovalRp();
            int? _errCode = 0;
            string _msg = String.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.SetProcessOperatingApproval(pRt, ref _errCode, ref _msg);
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        #endregion

        #region 調用WS_OpApp Service
        public GetRouteListRp GetRouteList(GetRouteListRt pRt) {
            GetRouteListRp _rp = new GetRouteListRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetRouteList(pRt, ref _msg);
                _rp.msg = _msg;
                _rp.wRecordCount = _rp.wLst.Count();

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.OP_SetChangeAppsPassword(pRt, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        #endregion

        #region "Face Process"
        /// <summary>
        /// 檢測Face，取得頭像相片，或將合影的相片分別取得各人的頭像
        /// </summary>
        public GetDetectFaceRp GetDetectFace(GetDetectFaceRt pRt) {
            GetDetectFaceRp _rp = new GetDetectFaceRp();
            string _msg = string.Empty;
            string _code = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetDetectFace(pRt, ref _code, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        /// <summary>
        /// 傳入FaceId等信息，找到相似的圖，取回Customer信息
        /// </summary>
        public GetIdentifyFaceRp GetIdentifyFace(GetIdentifyFaceRt pRt) {
            GetIdentifyFaceRp _rp = new GetIdentifyFaceRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetIdentifyFace(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        /// <summary>
        ///  保存face圖,如果是eOperateTran->wFaceGroupGuid有值 ，則調用add_photo，否則add_person
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public ResponseModels.OnlyMsgRp SetOperateTranFace(SetOperateTranFaceRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateTranFace(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp DeleteFacePhoto(DeleteFacePhotoRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            int? _errCode = 0;
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.DeleteFacePhoto(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        /// <summary>
        /// 客人的營運記錄
        /// </summary>
        public GetOperateTranDtl_ByCustomerRIDRp GetOperateTranDtl_ByCustomerRID(GetOperateTranDtl_ByCustomerRIDRt pRt) {
            GetOperateTranDtl_ByCustomerRIDRp _rp = new GetOperateTranDtl_ByCustomerRIDRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranDtl_ByCustomerRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.wRecordCount = 0;
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        #endregion  "Face Process"

        public GetIdentifyFaceRp GetOperateTranCustInfo(GetDetectFaceRt pRt) {
            GetIdentifyFaceRp _rp = new GetIdentifyFaceRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranCustInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTranDtl_ByCustomerListRp GetOperateTranDtl_ByCustomerList(GetOperateTranDtl_ByCustomerListRt pRt) {
            GetOperateTranDtl_ByCustomerListRp _rp = new GetOperateTranDtl_ByCustomerListRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranDtl_ByCustomerList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateLoacationGrpDtlRp GetOperateLoacationGrpDtl(GetOperateLocationMappingRt pRt) {
            GetOperateLoacationGrpDtlRp _rp = new GetOperateLoacationGrpDtlRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateLoacationGrpDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }
        public GetOperateLoacationGrpLstRp OP_GetValue_GetOperateLoacationGrpLst(Data.WS_OP.OP_GetValue_GetOperateLocationGrpLstRt pRt) {
            var _rp = new GetOperateLoacationGrpLstRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.OP_GetValue_GetOperateLoacationGrpLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.OnlyMsgRp OP_SetOperateLocationGrp(Data.WS_OP.OP_SetOperateLocationGrpRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            string _gameSiteCode = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.OP_SetOperateLocationGrp(pRt, ref _gameSiteCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateGameSite(Data.WS_OP.OP_SetOperateLocationGrpRt pRt, SetOperateLocationMappingRt pMappingRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateGameSite(pRt, pMappingRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateLocationMapping(SetOperateLocationMappingRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateLocationMapping(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public CheckOperateGameSiteRp CheckOperateGameSite(CheckOperateGameSiteRt pRt) {
            var _rp = new CheckOperateGameSiteRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wReturn = _info.CheckOperateGameSite(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public GetShiftUser_SameOperateRp GetShiftUser_SameOperate(GetShiftUser_SameOperateRt pRt) {
            GetShiftUser_SameOperateRp _rp = new GetShiftUser_SameOperateRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetShiftUser_SameOperate(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTranSectionTempRp GetOperateTranSectionTemp(GetOperateTranSectionTempRt pRt) {
            GetOperateTranSectionTempRp _rp = new GetOperateTranSectionTempRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranSectionTemp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTranSectionTempForCheckRp GetOperateTranSectionTempForCheck(GetOperateTranSectionTempForCheckRt pRt) {
            GetOperateTranSectionTempForCheckRp _rp = new GetOperateTranSectionTempForCheckRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranSectionTempForCheck(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            GetDocumentByRowIDRp _rp = new GetDocumentByRowIDRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetDocumentByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
                //if (_rp.wLst.Count > 0) {
                //    Binary bin = _rp.wLst[0].wFileData;
                //    _rp.wByteFileLst.Add(bin.ToArray());
                //}

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt) {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetDocumentByCategoryType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
                //if (_rp.wLst.Count > 0) {
                //    foreach (GetDocumentByCategoryTypeResult wResult in _rp.wLst) {
                //        Binary bin = wResult.wFileData;
                //        _rp.wByteFileLst.Add(bin.ToArray());
                //    }
                //}

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            SetDocumentRp _rp = new SetDocumentRp();
            string _msg = string.Empty;
            int? _ErrCode = null;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetDocument(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = null;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public GetCustomerRp GetCustomer(GetCustomerRt pRt) {
            GetCustomerRp _rp = new GetCustomerRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetCustomer(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetCustomerFilterRp GetCustomerFilter(GetCustomerFilterRt pRt) {
            GetCustomerFilterRp _rp = new GetCustomerFilterRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetCustomerFilter(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public SetCustomerRp SetCustomer(SetCustomerRt pRt) {
            SetCustomerRp _rp = new SetCustomerRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.ReturnRowID = _info.SetCustomer(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public GetOperateTranDtlCapitalRp GetOperateTranDtlCapital(GetOperateTranDtlCapitalRt pRt) {
            GetOperateTranDtlCapitalRp _rp = new GetOperateTranDtlCapitalRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranDtlCapital(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTranComp_ResendRp GetOperateTranComp_Resend(GetOperateTranComp_ResendRt pRt) {
            GetOperateTranComp_ResendRp _rp = new GetOperateTranComp_ResendRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranComp_Resend(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateCustPhotoByDocumentRp GetOperateCustPhotoByDocument(GetOperateCustPhotoByDocumentRt pRt) {
            GetOperateCustPhotoByDocumentRp _rp = new GetOperateCustPhotoByDocumentRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateCustPhotoByDocument(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateTranCustFace(SetOperateTranCustFaceRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            int? _code = 0;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateTranCustFace(pRt, ref _code, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public GetCustomerMappingByCustRIDRp GetCustomerMappingByCustRID(GetCustomerMappingByCustRIDRt pRt) {
            GetCustomerMappingByCustRIDRp _rp = new GetCustomerMappingByCustRIDRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetCustomerMappingByCustRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetCustomerMappingLstRp GetCustomerMappingLst(GetCustomerMappingLstRt pRt) {
            GetCustomerMappingLstRp _rp = new GetCustomerMappingLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetCustomerMappingLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetCustomerMapping(SetCustomerMappingRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            int? _code = 0;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetCustomerMapping(pRt, ref _code, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_msg ?? "") + (_ex.Message ?? "");
            }
            return _rp;
        }

        public GetOperateTableHisListRp GetOperateTableHisList(GetOperateTableHisListRt pRt) {
            GetOperateTableHisListRp _rp = new GetOperateTableHisListRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTableHisList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTableHis_ByRowIDRp GetOperateTableHis_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetOperateTableHis_ByRowIDRp _rp = new GetOperateTableHis_ByRowIDRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTableHis_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOperateTableHis(SetOperateTableHisRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;
            int? _code = 0;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOperateTableHis(pRt, ref _code, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetFollowStaffLstRp GetFollowStaffLst(GetFollowStaffLstRt pRt) {
            GetFollowStaffLstRp _rp = new GetFollowStaffLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetFollowStaffLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTranFollowLstRp GetOperateTranFollowLst(GetOperateTranFollowLstRt pRt) {
            GetOperateTranFollowLstRp _rp = new GetOperateTranFollowLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranFollowLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateLocationMappingRp GetOperateLocationMapping(GetOperateLocationMappingRt pRt) {
            GetOperateLocationMappingRp _rp = new GetOperateLocationMappingRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateLocationMapping(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessOperateTranFollow(SetProcessOperateTranFollowRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetProcessOperateTranFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetOpFollowShiftRp SetOpFollowShift(SetOpFollowShiftRt pRt) {
            SetOpFollowShiftRp _rp = new SetOpFollowShiftRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.RowID = _info.SetOpFollowShift(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOpFollowShiftLstRp GetOpFollowShiftLst(GetOpFollowShiftLstRt pRt) {
            GetOpFollowShiftLstRp _rp = new GetOpFollowShiftLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOpFollowShiftLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOpFollowShift_ByRowIDRp GetOpFollowShift_ByRowID(GetOpFollowShift_ByRowIDRt pRt) {
            GetOpFollowShift_ByRowIDRp _rp = new GetOpFollowShift_ByRowIDRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOpFollowShift_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst == null ? 0 : 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetAllLookUpByTypeLstRp GetAllLookUpByTypeLst(GetAllLookUpByTypeLstRt pRt) {
            GetAllLookUpByTypeLstRp _rp = new GetAllLookUpByTypeLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetAllLookUpByTypeLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOpFollowStaffLstForChooseRp GetOpFollowStaffLstForChoose(GetOpFollowStaffLstForChooseRt pRt) {
            GetOpFollowStaffLstForChooseRp _rp = new GetOpFollowStaffLstForChooseRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOpFollowStaffLstForChoose(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetOpStaffLocationMovement(SetOpStaffLocationMovementRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetOpStaffLocationMovement(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetUsrListForOperateRp GetUsrListForOperate(GetUsrListForOperateRt pRt) {
            GetUsrListForOperateRp _rp = new GetUsrListForOperateRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetUsrListForOperate(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }
        public ResponseModels.OnlyMsgRp SetProcessOpFollowStaff(SetProcessOpFollowStaffRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetProcessOpFollowStaff(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetOperateTranFollowAllMovementsByRefNoRp GetOperateTranFollowAllMovementsByRefNo(GetOperateTranFollowAllMovementsByRefNoRt pRt) {
            GetOperateTranFollowAllMovementsByRefNoRp _rp = new GetOperateTranFollowAllMovementsByRefNoRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                string lastUpdateStr = "";
                _rp.wLst = _info.GetOperateTranFollowAllMovementsByRefNo(pRt, ref lastUpdateStr, ref _msg);
                _rp.wLastUpdateStr = lastUpdateStr;
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTableHisListByRefNoRp GetOperateTableHisListByRefNo(GetOperateTableHisListByRefNoRt pRt) {
            GetOperateTableHisListByRefNoRp _rp = new GetOperateTableHisListByRefNoRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTableHisListByRefNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetOperateTranFollowByRefNoRp GetOperateTranFollowByRefNo(GetOperateTranFollowByRefNoRt pRt) {
            GetOperateTranFollowByRefNoRp _rp = new GetOperateTranFollowByRefNoRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetOperateTranFollowByRefNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public ResponseModels.OnlyMsgRp SetProcessOperateTranFollowMovement(SetProcessOperateTranFollowMovementRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetProcessOperateTranFollowMovement(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetMOpFollowShiftLstRp GetMOpFollowShiftLst(GetMOpFollowShiftLstRt pRt) {
            GetMOpFollowShiftLstRp _rp = new GetMOpFollowShiftLstRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetMOpFollowShiftLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetMOpFollowShift_ByRowIDRp GetMOpFollowShift_ByRowID(GetMOpFollowShift_ByRowIDRt pRt) {
            GetMOpFollowShift_ByRowIDRp _rp = new GetMOpFollowShift_ByRowIDRp();
            string _msg = string.Empty;
            try {
                OperateDbInfo _info = new OperateDbInfo();
                _rp.wLst = _info.GetMOpFollowShift_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst == null ? 0 : 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }
        public ResponseModels.OnlyMsgRp SetProcessMOpFollowShift(SetProcessMOpFollowShiftRt pRt) {
            var _rp = new ResponseModels.OnlyMsgRp();
            string _msg = string.Empty;

            try {
                OperateDbInfo _info = new OperateDbInfo();
                _info.SetProcessMOpFollowShift(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }
    }
}
