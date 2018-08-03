using System;
using System.Linq;
using System.ServiceModel;
using RollsMary.Data.RequestModels.Accounting;
using RollsMary.Wcf.ResponseModels.Accounting;
using RollsMary.Data.Infos.Accounting;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.Helpers;
using RollsMary.Data.RequestModels;
using RollsMary.Data;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.ResponseModels;
using Newtonsoft.Json;

namespace RollsMary.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "AccountingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select AccountingService.svc or AccountingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class AccountingService : IAccountingService {


        public GetGlDeptListRp GetGlDeptList(GetGlDeptListRt pRt) {
            GetGlDeptListRp _rp = new GetGlDeptListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetGlDeptList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetGlCoaLstRp GetGlCoaLst(GetGlCoaLstRt pRt) {
            GetGlCoaLstRp _rp = new GetGlCoaLstRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetGlCoaLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.SetBaseRp SetGlCoa(SetGlCoaRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();

            try {
                AccountingInfo _info = new AccountingInfo();
                _rtn.ReturnRowID = _info.SetGlCoa(pRt, ref _ErrCode, ref _msg);
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public GetCOAOptionsRp GetCOAOptions(GetCOAOptionsRt pRt) {
            GetCOAOptionsRp _rp = new GetCOAOptionsRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetCOAOptions(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVouDtlRp GetVouDtl(GetVouDtlRt pRt) {
            GetVouDtlRp _rp = new GetVouDtlRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetVouDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVouListRp GetVouList(GetVouListRt pRt) {
            GetVouListRp _rp = new GetVouListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetVouList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVouPrefixListRp GetVouPrefixList() {
            GetVouPrefixListRp _rp = new GetVouPrefixListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetVouPrefixList(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetUniqueIDRp GetUniqueID(GetUniqueIDRt pRt) {
            GetUniqueIDRp _rp = new GetUniqueIDRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetUniqueID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetGlVou_ByRowIDRp GetGlVou_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetGlVou_ByRowIDRp _rp = new GetGlVou_ByRowIDRp();
            string _msg = String.Empty;

            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetGlVou_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetGlVouDtl_ByVouIDRp GetGlVouDtl_ByVouID(GetGlVouDtl_ByVouIDRt pRt) {
            GetGlVouDtl_ByVouIDRp _rp = new GetGlVouDtl_ByVouIDRp();
            string _msg = String.Empty;

            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetGlVouDtl_ByVouID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public OnlyMsgRp GlVouCUD(GlVouCUDRt rt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            string _msg = string.Empty;
            int? _errcode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.msg = _info.GlVouCUD(rt, ref _errcode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public OnlyMsgRp SetVoucherReviewStatus(SetVoucherReviewStatusRt rt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            string _msg = string.Empty;
            int? _errcode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.msg = _info.SetVoucherReviewStatus(rt, ref _errcode, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetLatestCurrentRp GetLatestCurrent(GetLatestCurrentRt pRt) {
            GetLatestCurrentRp _rp = new GetLatestCurrentRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetLatestCurrent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetVouDtlEventCodeRp GetVouDtlEventCode(GetVouDtlEventCodeRt pRt) {
            GetVouDtlEventCodeRp _rp = new GetVouDtlEventCodeRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetVouDtlEventCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRoleProgDtlListRp GetRoleProgDtlList(GetRoleProgDtlListRt pRt) {
            GetRoleProgDtlListRp _rp = new GetRoleProgDtlListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetRoleProgDtlList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public ResponseModels.GenAccessTokenRp GenAccessToken(RollsMary.Data.RequestModels.GenAccessTokenRt rt) {
            ResponseModels.GenAccessTokenRp _rp = new ResponseModels.GenAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                _rp.bToken = _info.GenAccessToken(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollingService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetGlVouImageListRp GetGlVouImageList(GetGlVouImageListRt pRt) {
            GetGlVouImageListRp _rp = new GetGlVouImageListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetGlVouImageList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public OnlyMsgRp SetGlVouImage(SetGlVouImageRt rt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            string _msg = string.Empty;
            int? _errcode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.msg = _info.SetGlVouImage(rt, ref _msg, ref _errcode);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetSysPeriodListRp GetSysPeriodList() {
            GetSysPeriodListRp _rp = new GetSysPeriodListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetSysPeriodList(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetFxMasterLstRp GetFxMasterLst() {
            GetFxMasterLstRp _rp = new GetFxMasterLstRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetFxMasterLst(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetNormalFxMasterRp GetNormalFxMaster() {
            GetNormalFxMasterRp _rp = new GetNormalFxMasterRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetNormalFxMaster(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetFxRateListRp GetFxRateList(GetFxRateListRt pRt) {
            GetFxRateListRp _rp = new GetFxRateListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetFxRateList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetFxRate_ByRowIDRp GetFxRate_ByRowID(GetByRowIdRt pRt) {
            GetFxRate_ByRowIDRp _rp = new GetFxRate_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetFxRate_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public OnlyMsgRp SetFxRate(SetFxRateRt rt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            string _msg = string.Empty;
            int? _errcode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.msg = _info.SetFxRate(rt, ref _msg, ref _errcode);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetGlDept_ByRowIDRp GetGlDept_ByRowID(GetByRowIdRt pRt) {
            GetGlDept_ByRowIDRp _rp = new GetGlDept_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetGlDept_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {

                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;

        }

        public SetBaseRp SetGlDept(SetGlDeptRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.SetBaseRp _rtn = new ResponseModels.SetBaseRp();
            try {
                AccountingInfo _info = new AccountingInfo();
                _rtn.ReturnRowID = _info.SetGlDept(pRt, ref _ErrCode, ref _msg) ?? -1;
                _rtn.msg = _msg;


            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rtn);
            return _rtn;
        }

        public GetCompExpShareListRp GetCompExpShareList(GetCompExpShareListRt pRt) {
            GetCompExpShareListRp _rp = new GetCompExpShareListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetCompExpShareList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;

        }

        public GetCompExpShare_ByRowIDRp GetCompExpShare_ByRowID(GetByRowIdRt pRt) {
            GetCompExpShare_ByRowIDRp _rp = new GetCompExpShare_ByRowIDRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetCompExpShare_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCompExpGrpRp GetCompExpGrp() {
            GetCompExpGrpRp _rp = new GetCompExpGrpRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetCompExpGrp(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public OnlyMsgRp SetCompExpShare(SetCompExpShareRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            ResponseModels.OnlyMsgRp _rtn = new ResponseModels.OnlyMsgRp();
            try {
                AccountingInfo _info = new AccountingInfo();
                _rtn.msg = _info.SetCompExpShare(pRt, ref _msg, ref _ErrCode);
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rtn;
        }

        public GetVouDtlListRp GetVouDtlList(GetVouDtlListRt pRt) {
            GetVouDtlListRp _rp = new GetVouDtlListRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetVouDtlList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountingMiscItemRp GetAccountingMiscItem(GetAccountingMiscItemRt pRt) {
            GetAccountingMiscItemRp _rp = new GetAccountingMiscItemRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingMiscItem(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAccountingMiscLstRp GetAccountingMiscLst(GetAccountingMiscLstRt pRt) {
            GetAccountingMiscLstRp _rp = new GetAccountingMiscLstRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingMiscLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountingMiscLstByGrpRp GetAccountingMiscLstByGrp(GetAccountingMiscLstByGrpRt pRt) {
            GetAccountingMiscLstByGrpRp _rp = new GetAccountingMiscLstByGrpRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingMiscLstByGrp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAccountingMiscRp GetAccountingMisc(GetAccountingMiscRt pRt) {
            GetAccountingMiscRp _rp = new GetAccountingMiscRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingMisc(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetAccountingMiscRp SetAccountingMisc(SetAccountingMiscRt pRt) {
            SetAccountingMiscRp _rp = new SetAccountingMiscRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.SetAccountingMisc(pRt, ref _ErrCode, ref _msg);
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

        public GetAccountingIncomeItemRp GetAccountingIncomeItem(GetAccountingIncomeItemRt pRt) {
            GetAccountingIncomeItemRp _rp = new GetAccountingIncomeItemRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingIncomeItem(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAccountingIncomeLstRp GetAccountingIncomeLst(GetAccountingIncomeLstRt pRt) {
            GetAccountingIncomeLstRp _rp = new GetAccountingIncomeLstRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingIncomeLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountingIncomeLstByGrpRp GetAccountingIncomeLstByGrp(GetAccountingIncomeLstByGrpRt pRt) {
            GetAccountingIncomeLstByGrpRp _rp = new GetAccountingIncomeLstByGrpRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingIncomeLstByGrp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetAccountingIncomeRp GetAccountingIncome(GetAccountingIncomeRt pRt) {
            GetAccountingIncomeRp _rp = new GetAccountingIncomeRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingIncome(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetAccountingIncomeRp SetAccountingIncome(SetAccountingIncomeRt pRt) {
            SetAccountingIncomeRp _rp = new SetAccountingIncomeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.SetAccountingIncome(pRt, ref _ErrCode, ref _msg);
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
        public GetAccountingConditionLstRp GetAccountingConditionLst(GetAccountingConditionLstRt pRt) {
            GetAccountingConditionLstRp _rp = new GetAccountingConditionLstRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingConditionLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAccountingConditionRp GetAccountingCondition(GetAccountingConditionRt pRt) {
            GetAccountingConditionRp _rp = new GetAccountingConditionRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingCondition(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        
        public SetAccountingConditionRp SetAccountingCondition(SetAccountingConditionRt pRt) {
            SetAccountingConditionRp _rp = new SetAccountingConditionRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.SetAccountingCondition(pRt, ref _ErrCode, ref _msg);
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

        public GetAccountingAgentShareRp GetAccountingAgentShare(GetAccountingAgentShareRt pRt) {
            GetAccountingAgentShareRp _rp = new GetAccountingAgentShareRp();
            string _msg = string.Empty;
            try {
                AccountingInfo _info = new AccountingInfo();
                _rp.wLst = _info.GetAccountingAgentShare(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        
    }
}
