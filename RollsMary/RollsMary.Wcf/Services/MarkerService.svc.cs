using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.MarkerContext;
using RollsMary.Data.Infos.Marker;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.Marker;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Wcf.Interfaces;
using RollsMary.Wcf.ResponseModels.Marker;
using SwaggerWcf.Attributes;
using System;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "MarkerService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select MarkerService.svc or MarkerService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    [SwaggerWcf("/MarkerService.svc")]
    [SwaggerWcfTag("MarkerService")]

    public class MarkerService : IMarkerService {

        [SwaggerWcfTag("MarkerService")]
        public GetAgentCreditRp GetAgentCredit(GetAgentCreditRt pRt) {
            GetAgentCreditRp _rp = new GetAgentCreditRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentCredit(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        [SwaggerWcfTag("MarkerService")]
        public GetAgentCredit_ByFilterRp GetAgentCredit_ByFilter(GetAgentCredit_ByFilterRt pRt) {
            GetAgentCredit_ByFilterRp _rp = new GetAgentCredit_ByFilterRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentCredit_ByFilter(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTranRp GetCapitalTran(GetCapitalTranRt pRt) {
            GetCapitalTranRp _rp = new GetCapitalTranRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCapitalTran(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTran_ByRowIDRp GetGetCapitalTran_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCapitalTran_ByRowIDRp _rp = new GetCapitalTran_ByRowIDRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wResult = _info.GetCapitalTran_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public GetCapitalTranWithSameRefNoRp GetCapitalTranWithSameRefNo(GetCapitalTranWithSameRefNoRt pRt) {
            GetCapitalTranWithSameRefNoRp _rp = new GetCapitalTranWithSameRefNoRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCapitalTranWithSameRefNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditTran_ByKeyRp GetCreditTran_ByKey(RollsMary.Data.RequestModels.GetByKeyRt pRt) {
            GetCreditTran_ByKeyRp _rp = new GetCreditTran_ByKeyRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCreditTran_ByKey(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public string SetCreditTran(SetCreditTranRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rtn = _info.SetCreditTran(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public string SetCapitalTran(SetCapitalTranRt pRt) {
            //int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                //_rtn = _info.SetCreditTran(pRt, ref _ErrCode, ref _msg);
            } catch (Exception _ex) {
                _rtn = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rtn;
        }

        public ResponseModels.CollectionRp<CheckBindingBPlayRefNoResult> CheckBindingBPlayRefNo(CheckBindingRefNoRt pRt) {
            var _rp = new ResponseModels.CollectionRp<CheckBindingBPlayRefNoResult>();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.CheckBindingBPlayRefNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.CollectionRp<CheckBindingFBPlayRefNoResult> CheckBindingFBPlayRefNo(CheckBindingRefNoRt pRt) {
            var _rp = new ResponseModels.CollectionRp<CheckBindingFBPlayRefNoResult>();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.CheckBindingFBPlayRefNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.CollectionRp<CheckBindingForeignTourNoResult> CheckBindingForeignTourNo(CheckBindingRefNoRt pRt) {
            var _rp = new ResponseModels.CollectionRp<CheckBindingForeignTourNoResult>();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.CheckBindingForeignTourNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.CollectionRp<CheckBindingOperateRefNoResult> CheckBindingOperateRefNo(CheckBindingRefNoRt pRt) {
            var _rp = new ResponseModels.CollectionRp<CheckBindingOperateRefNoResult>();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.CheckBindingOperateRefNo(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSpecialIOUTranByCageRp GetSpecialIOUTranByCage(GetSpecialIOUTranByCageRt pRt) {
            GetSpecialIOUTranByCageRp _rp = new GetSpecialIOUTranByCageRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpecialIOUTranByCage(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSpecialIOUTranReturnRp GetSpecialIOUTranReturn(GetSpecialIOUTranReturnRt pRt) {
            GetSpecialIOUTranReturnRp _rp = new GetSpecialIOUTranReturnRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpecialIOUTranReturn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ResponseModels.BoolRp CreditCheckExists(CreditCheckExistsRt pRt) {
            var _rp = new ResponseModels.BoolRp();
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.Result = _info.CreditCheckExists(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = _ex.Message;
                _rp.Result = null;
            }

            return _rp;
        }

        //Marker 貸款管理

        #region "Marker 貸款管理"

        /// <summary>
        /// MarkerLst 貸款管理/個人貸款管理列表
        /// </summary>
        public GetIOUTran_ByCageRp GetIOUTran_ByCage(GetIOUTran_ByCageRt pRt) {
            GetIOUTran_ByCageRp _rp = new GetIOUTran_ByCageRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_ByCage(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        /// <summary>
        /// MarkerLst/Dtl Return貸款管理-->還款記錄
        /// </summary>
        public GetIOUTran_ReturnRp GetIOUTran_Return(GetIOUTran_ReturnRt pRt) {
            GetIOUTran_ReturnRp _rp = new GetIOUTran_ReturnRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_Return(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUTran_Return_MarkerDtlRp GetIOUTran_Return_MarkerDtl(GetIOUTran_ReturnRt pRt) {
            GetIOUTran_Return_MarkerDtlRp _rp = new GetIOUTran_Return_MarkerDtlRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_Return_MarkerDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        /// <summary>
        /// 貸款管理--記錄--byRowID
        /// </summary>
        public GetIOUTran_ByRowIDRp GetIOUTran_ByRowID(GetIOUTran_ByRowIDRt pRt) {
            GetIOUTran_ByRowIDRp _rp = new GetIOUTran_ByRowIDRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        /*Comment原因：沒有用到，改為Set_TransferCentre
        /// <summary>
        /// 貸款管理--記錄-Set
        /// </summary>
        public SetIOUTranRp SetIOUTran(SetIOUTranRt pRt) {
            SetIOUTranRp _rp = new SetIOUTranRp();

            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.ReturnRowID = _info.SetIOUTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }
            Util.UpdateSetBaseRpReturn(_rp);
            return _rp;
        }
        */

        /// <summary>
        /// 取得M息,  MarkerDtlViewModel & 	SpecialMarkerDtlViewModel會用到.
        /// 舊代碼：Wcf.QuerySP.cs-> GetIOUPenalty_Grp  + lo.Entities.OrderBy(q => q.wCompNo).ThenBy(q => q.wRefNo).FirstOrDefault()
        /// </summary>
        public GetIOUPenalty_Grp_FirstRow_MarkerRp GetIOUPenalty_Grp_FirstRow(GetIOUPenalty_Grp_FirstRow_MarkerRt pRt) {
            GetIOUPenalty_Grp_FirstRow_MarkerRp _rp = new GetIOUPenalty_Grp_FirstRow_MarkerRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUPenalty_Grp_FirstRow(pRt, ref _msg);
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
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public ResponseModels.Report.GetExcelExportRp ExcelExport(RollsMary.Data.RequestModels.GetExcelExportRt rt) {
            ResponseModels.Report.GetExcelExportRp _rp = new ResponseModels.Report.GetExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "OthersService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GetAgentAuthByCodeInRp GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rp = new GetAgentAuthByCodeInRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentAuthByCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUBonusStatusRp GetIOUBonusStatus(GetIOUBonusStatusRt pRt) {
            GetIOUBonusStatusRp _rp = new GetIOUBonusStatusRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUBonusStatus(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUCreditSummaryRp GetIOUCreditSummary(GetIOUCreditSummaryRt pRt) {
            GetIOUCreditSummaryRp _rp = new GetIOUCreditSummaryRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUCreditSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUCreditSummaryV2Rp GetIOUCreditSummaryV2(GetIOUCreditSummaryV2Rt pRt) {
            GetIOUCreditSummaryV2Rp _rp = new GetIOUCreditSummaryV2Rp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUCreditSummaryV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt pRt) {
            GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp _rp = new GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentIOUContractNoListRp GetAgentIOUContractNoList(GetAgentIOUContractNoListRt pRt) {
            GetAgentIOUContractNoListRp _rp = new GetAgentIOUContractNoListRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentIOUContractNoList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentSummary_UpLvInfoRp GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt) {
            GetAgentSummary_UpLvInfoRp _rp = new GetAgentSummary_UpLvInfoRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentSummary_UpLvInfo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUTran_Count_WithSameRefNoRp GetIOUTran_Count_WithSameRefNo(GetIOUTran_Count_WithSameRefNoRt pRt) {
            GetIOUTran_Count_WithSameRefNoRp _rp = new GetIOUTran_Count_WithSameRefNoRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wRecordCount = _info.GetIOUTran_Count_WithSameRefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetCustWinLossTranOnBoardRp GetCustWinLossTranOnBoard(GetCustWinLossTranOnBoardRt pRt) {
            GetCustWinLossTranOnBoardRp _rp = new GetCustWinLossTranOnBoardRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wRecordCount = _info.GetCustWinLossTranOnBoard(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetAgentChipSummary_AmountByCurrCodeRp GetAgentChipSummary_AmountByCurrCode(GetAgentChipSummary_AmountByCurrCodeRt pRt) {
            GetAgentChipSummary_AmountByCurrCodeRp _rp = new GetAgentChipSummary_AmountByCurrCodeRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentChipSummary_AmountByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                _rp.wRecordCount = 0;
            }
            return _rp;
        }

        public GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt) {
            GetAgentSummary_BAmountByCurrCodeRp _rp = new GetAgentSummary_BAmountByCurrCodeRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentSummary_BAmountByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt) {
            GetAgentSummary_HoldChipAmtByCurrCodeRp _rp = new GetAgentSummary_HoldChipAmtByCurrCodeRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentSummary_HoldChipAmtByCurrCode(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rp = new GetChipTranRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetChipTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSelfTotalAmtByAgentCodeInRp GetAgentSelfTotalAmtByAgentCodeIn(GetAgentSelfTotalAmtByAgentCodeInRt pRt) {
            GetAgentSelfTotalAmtByAgentCodeInRp _rp = new GetAgentSelfTotalAmtByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wAgentSelfTotalAmount = _info.GetAgentSelfTotalAmtByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wAgentSelfTotalAmount = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion "Marker 貸款管理"

        public GetSpecialIOUTranByCage_ReturnRp GetSpecialIOUTranByCage_Return(GetSpecialIOUTranByCage_ReturnRt pRt) {
            string _msg = string.Empty;
            GetSpecialIOUTranByCage_ReturnRp _rp = new GetSpecialIOUTranByCage_ReturnRp();
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpecialIOUTranByCage_Return(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSpecialIOUTran_SameRefNoRp GetSpecialIOUTran_SameRefNo(GetSpecialIOUTran_SameRefNoRt pRt) {
            GetSpecialIOUTran_SameRefNoRp _rp = new GetSpecialIOUTran_SameRefNoRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpecialIOUTran_SameRefNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIOUTran_BySIOURefNoRp GetIOUTran_BySIOURefNo(GetIOUTran_BySIOURefNoRt pRt) {
            GetIOUTran_BySIOURefNoRp _rp = new GetIOUTran_BySIOURefNoRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_BySIOURefNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSpecialIOUTran_ByRowIdRp GetSpecialIOUTran_ByRowId(GetSpecialIOUTran_ByRowIdRt pRt) {
            GetSpecialIOUTran_ByRowIdRp _rp = new GetSpecialIOUTran_ByRowIdRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpecialIOUTran_ByRowId(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetSPOrIOUTranForRelationRp GetSPOrIOUTranForRelation(GetSPOrIOUTranForRelationRt pRt) {
            GetSPOrIOUTranForRelationRp _rp = new GetSPOrIOUTranForRelationRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSPOrIOUTranForRelation(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public CheckForeignTourNoRp CheckForeignTourNo(CheckForeignTourNoRt pRt) {
            CheckForeignTourNoRp _rp = new CheckForeignTourNoRp();
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wResult = _info.CheckForeignTourNo(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wResult = false;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        #region "sms"

        //public RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl1TemplateRp GetSMSLvl1Template(RollsMary.Data.RequestModels.SMS.GetSMSTemplateRt pRt) {
        //    RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl1TemplateRp _rp = new RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl1TemplateRp();
        //    string _msg = String.Empty;

        //    try {
        //        RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
        //        _rp.wLst = _info.GetSMSLvl1Template(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl2TemplateRp GetSMSLvl2Template(RollsMary.Data.RequestModels.SMS.GetSMSTemplateRt pRt) {
        //    RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl2TemplateRp _rp = new RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl2TemplateRp();
        //    string _msg = String.Empty;

        //    try {
        //        RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
        //        _rp.wLst = _info.GetSMSLvl2Template(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl3TemplateRp GetSMSLvl3Template(RollsMary.Data.RequestModels.SMS.GetSMSTemplateRt pRt) {
        //    RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl3TemplateRp _rp = new RollsMary.Wcf.ResponseModels.SMS.GetSMSLvl3TemplateRp();
        //    string _msg = String.Empty;

        //    try {
        //        RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
        //        _rp.wLst = _info.GetSMSLvl3Template(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public RollsMary.Wcf.ResponseModels.SMS.GetDataTableRp GetLastRowDataWithName(RollsMary.Data.RequestModels.SMS.GetLastRowDataWithNameRt pRt) {
        //    RollsMary.Wcf.ResponseModels.SMS.GetDataTableRp _rp = new RollsMary.Wcf.ResponseModels.SMS.GetDataTableRp();
        //    string _msg = String.Empty;

        //    try {
        //        RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
        //        _rp.wData = _info.GetLastRowDataWithName(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wData = null;
        //    }

        //    return _rp;
        //}

        //public RollsMary.Wcf.ResponseModels.SMS.GetDataTableRp GetDataWithStoredProcedure(RollsMary.Data.RequestModels.SMS.GetDataWithStoredProcedureRt pRt) {
        //    RollsMary.Wcf.ResponseModels.SMS.GetDataTableRp _rp = new RollsMary.Wcf.ResponseModels.SMS.GetDataTableRp();
        //    string _msg = String.Empty;

        //    try {
        //        RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
        //        _rp.wData = _info.GetDataWithStoredProcedure(pRt, ref _msg);
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    }
        //    catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wData = null;
        //    }

        //    return _rp;
        //}

        #endregion "sms"

        #region //Marker 月結貸款配置管理

        public GetIOUBonusWorkListRp GetIOUBonusWorkList(GetIOUBonusWorkListRt pRt) {
            GetIOUBonusWorkListRp _rp = new GetIOUBonusWorkListRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUBonusWorkList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetIOUBonusWorkListRp SetIOUBonusWorkList(SetIOUBonusWorkListRt pRt) {
            SetIOUBonusWorkListRp _rp = new SetIOUBonusWorkListRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarkerInfo _info = new MarkerInfo();
                _info.SetIOUBonusWorkList(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetIOUBonusWorkListDtlRp GetIOUBonusWorkListDtl(GetIOUBonusWorkListDtlRt pRt) {
            GetIOUBonusWorkListDtlRp _rp = new GetIOUBonusWorkListDtlRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUBonusWorkListDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion //Marker 月結貸款配置管理

        #region marker printout

        public GetVwIOUTran_ByRowIDOutStandingRp GetVwIOUTran_ByRowIDOutStanding(GetVwIOUTran_ByRowIDOutStandingRt pRt) {
            GetVwIOUTran_ByRowIDOutStandingRp _rp = new GetVwIOUTran_ByRowIDOutStandingRp();
            try {
                MarkerInfo _info = new MarkerInfo();
                string pBorrower = string.Empty;
                string pCustIDNo = string.Empty;
                decimal _result = _info.GetVwIOUTran_ByRowIDOutStanding(pRt, ref pBorrower, ref pCustIDNo);
                _rp.wResult = _result;
                _rp.wBorrower = pBorrower;
                _rp.wCustIDNo = pCustIDNo;
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wResult = 0;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUTran_RptAustRp GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt) {
            GetIOUTran_RptAustRp _rp = new GetIOUTran_RptAustRp();
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.m_result = _info.GetIOUTran_RptAust(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.m_result = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentByCodeInRp GetAgentByCodeIn(RollsMary.Data.RequestModels.GetAgentByCodeInRt pRt) {
            GetAgentByCodeInRp _rp = new GetAgentByCodeInRp();
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.m_result = _info.GetAgentByCodeIn(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.m_result = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        #endregion marker printout

        public GetIOUPenaltyGenInfoRp GetIOUPenaltyGenInfo(GetIOUPenaltyGenInfoRt pRt) {
            GetIOUPenaltyGenInfoRp _rp = new GetIOUPenaltyGenInfoRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wData = _info.GetIOUPenaltyGenInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRptIOUPenalty_DtlRp GetRptIOUPenalty_Dtl(GetRptIOUPenalty_DtlRt pRt) {
            GetRptIOUPenalty_DtlRp _rp = new GetRptIOUPenalty_DtlRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetRptIOUPenalty_Dtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetSpecialIOUPenalty_DtlRp GetSpecialIOUPenalty_Dtl(GetSpecialIOUPenalty_DtlRt pRt) {
            GetSpecialIOUPenalty_DtlRp _rp = new GetSpecialIOUPenalty_DtlRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpecialIOUPenalty_Dtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rp = new GetAgentCapitalRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentCapital(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt) {
            GetAgentCredit_AgentSummaryRp _rp = new GetAgentCredit_AgentSummaryRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentCredit_AgentSummary(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetPrintData_IOUTranRp GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt) {
            GetPrintData_IOUTranRp _rp = new GetPrintData_IOUTranRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wResult = _info.GetPrintData_IOUTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUTran_BySearchRp GetIOUTran_BySearch(GetIOUTran_BySearchRt pRt) {
            GetIOUTran_BySearchRp _rp = new GetIOUTran_BySearchRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_BySearch(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetSpIOUTran_BySearchRp GetSpIOUTran_BySearch(GetIOUTran_BySearchRt pRt) {
            GetSpIOUTran_BySearchRp _rp = new GetSpIOUTran_BySearchRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetSpIOUTran_BySearch(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCheckAgentCreditExpiryDateRp GetCheckAgentCreditExpiryDate(GetCheckAgentCreditExpiryDateRt pRt) {
            GetCheckAgentCreditExpiryDateRp _rp = new GetCheckAgentCreditExpiryDateRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wResult = _info.GetCheckAgentCreditExpiryDate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        //public GetCentroidPersonCheckHTMLRp GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt, ref string pMsg) {
        //    GetCentroidPersonCheckHTMLRp _rp = new GetCentroidPersonCheckHTMLRp();
        //    string _msg = string.Empty;

        //    try {
        //        MarkerInfo _info = new MarkerInfo();
        //        _rp = _info.GetCentroidPersonCheckHTML(pRt, ref _msg);

        //    } catch (Exception _ex) {
        //        AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
        //    }
        //    return _rp;
        //}

        public GetIOUContractNoRp GetIOUContractNo(GetIOUContractNoRt pRt) {
            GetIOUContractNoRp _rp = new GetIOUContractNoRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUContractNo(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUTran_ByGuidRp GetIOUTran_ByGuid(GetIOUTran_ByGuidRt pRt) {
            GetIOUTran_ByGuidRp _rp = new GetIOUTran_ByGuidRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTran_ByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetIOUTranSource_ByGuidRp GetIOUTranSource_ByGuid(GetIOUTran_ByGuidRt pRt) {
            GetIOUTranSource_ByGuidRp _rp = new GetIOUTranSource_ByGuidRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTranSource_ByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCreditTranPresetByAgentCodeInRp GetCreditTranPresetByAgentCodeIn(GetCreditTranPresetByAgentCodeInRt pRt) {
            GetCreditTranPresetByAgentCodeInRp _rp = new GetCreditTranPresetByAgentCodeInRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCreditTranPresetByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }


        public GetCreditApplicationListRp GetCreditApplicationList(GetCreditApplicationListRt pRt) {
            GetCreditApplicationListRp _rp = new GetCreditApplicationListRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCreditApplicationList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetCreditTranPresetByRowIDRp GetCreditTranPresetByRowID(GetByRowIdRt pRt) {
            GetCreditTranPresetByRowIDRp _rp = new GetCreditTranPresetByRowIDRp();
            string _msg = string.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetCreditTranPresetByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count();
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetCreditTranPresetRp SetCreditTranPreset(SetCreditTranPresetRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;
            SetCreditTranPresetRp _rp = new SetCreditTranPresetRp();

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.SetCreditTranPreset(pRt, ref _ErrCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public SetCreditTranPresetAmtDateExtendRp SetCreditTranPresetAmtDateExtend(SetCreditTranPresetAmtDateExtendRt pRt) {
            int? _ErrCode = 0;
            string _msg = String.Empty;
            string _rtn = String.Empty;
            SetCreditTranPresetAmtDateExtendRp _rp = new SetCreditTranPresetAmtDateExtendRp();

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.SetCreditTranPresetAmtDateExtend(pRt, ref _ErrCode, ref _msg);
                _rp.msg = _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        public GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rp = new GetTelebetTranDtlRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetTelebetTranDtl(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTelebetTranDtlRp SetTelebetTranDtl(SetTelebetTranDtlRt pRt) {
            SetTelebetTranDtlRp _rp = new SetTelebetTranDtlRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wData = _info.SetTelebetTranDtl(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = -1;
            }

            return _rp;
        }

        public SetIOUTranRoveRefNoRp SetIOUTranRoveRefNo(SetIOUTranRoveRefNoRt pRt) {
            SetIOUTranRoveRefNoRp _rp = new SetIOUTranRoveRefNoRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarkerInfo _info = new MarkerInfo();
                _info.SetIOUTranRoveRefNo(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetIOUTranForRoveRefNoRp GetIOUTranForRoveRefNo(GetIOUTranForRoveRefNoRt pRt) {
            GetIOUTranForRoveRefNoRp _rp = new GetIOUTranForRoveRefNoRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIOUTranForRoveRefNo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt) {
            GetTelebetAgentWalletTranByRowIDRp _rp = new GetTelebetAgentWalletTranByRowIDRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetTelebetAgentWalletTranByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt) {
            SetProcessTelebetAgentWalletTranRp _rp = new SetProcessTelebetAgentWalletTranRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.ReturnRowID = _info.SetProcessTelebetAgentWalletTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }
            return _rp;
        }

        public CheckAgentIsCanCancelCreditRp CheckAgentIsCanCancelCredit(CheckAgentIsCanCancelCreditRt pRt) {
            CheckAgentIsCanCancelCreditRp _rp = new CheckAgentIsCanCancelCreditRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.CheckAgentIsCanCancelCredit(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetIVRActionVerifyRequestDtlByRidRp GetIVRActionVerifyRequestDtlByRid(GetIVRActionVerifyRequestDtlByRidRt pRt) {
            GetIVRActionVerifyRequestDtlByRidRp _rp = new GetIVRActionVerifyRequestDtlByRidRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetIVRActionVerifyRequestDtlByRid(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetIVRActionVerifyRequestDtlRp SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt) {
            SetIVRActionVerifyRequestDtlRp _rp = new SetIVRActionVerifyRequestDtlRp();
            string _msg = string.Empty;
            int? _errCode = null;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.RowID = _info.SetIVRActionVerifyRequestDtl(pRt, ref _msg, ref _errCode);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetBPlayTranDtl_MarkerRp GetBPlayTranDtl_Marker(GetBPlayTranDtl_MarkerRt pRt) {
            GetBPlayTranDtl_MarkerRp _rp = new GetBPlayTranDtl_MarkerRp();
            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetBPlayTranDtl_Marker(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rp = new GetBlackListInfoByMatchKeyV2Rp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetBlackListInfoByMatchKeyV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region "SUNERP"
        /// <summary>
        ///  2018-11-14 R#52752  SCM V3 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>

        public GetTelebetWalletTranByRowIDRp GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt) {
            GetTelebetWalletTranByRowIDRp _rp = new GetTelebetWalletTranByRowIDRp();
            string _msg = string.Empty;
            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetTelebetWalletTranByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        /// <summary>
        /// 2018-11-14 R#52752  SCM V3 
        /// </summary>
        /// <param name="pRt"></param>
        /// <returns></returns>
        public SetProcessTelebetWalletTranRp SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt) {
            SetProcessTelebetWalletTranRp _rp = new SetProcessTelebetWalletTranRp();
            string _msg = String.Empty;
            int? _errCode = -1;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.ReturnRowID = _info.SetProcessTelebetWalletTran(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.ReturnRowID = -1;
            }
            return _rp;
        }

        public GetAgentOverdueMarkerSummaryByAgentCodeInRp GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt) {
            GetAgentOverdueMarkerSummaryByAgentCodeInRp _rp = new GetAgentOverdueMarkerSummaryByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetAgentOverdueMarkerSummaryByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetInstantRebateApplication_ByAgentCodeInRp GetInstantRebateApplication_ByAgentCodeIn(GetInstantRebateApplication_ByAgentCodeInRt pRt) {
            GetInstantRebateApplication_ByAgentCodeInRp _rp = new GetInstantRebateApplication_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                MarkerInfo _info = new MarkerInfo();
                _rp.wLst = _info.GetInstantRebateApplication_ByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion "SUNERP"
    }
}