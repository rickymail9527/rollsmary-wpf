using Newtonsoft.Json;
using RollsMary.Data;
using RollsMary.Data.DataContext.BaseContext;
using RollsMary.Data.Helpers;
using RollsMary.Data.Infos.Base;
using RollsMary.Data.RequestModels.Base;
using RollsMary.Data.RequestModels.CRMBar;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Wcf.ResponseModels.Base;
using RollsMary.Wcf.ResponseModels.CRMBar;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;


namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "RollsMaryService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select RollsMaryService.svc or RollsMaryService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public partial class BaseService : Interfaces.IBaseService {

        public GetUserRp GetUser(GetUserRt pRt) {
            GetUserRp _rp = new GetUserRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetUsr(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrSMSTel_BASERp GetUsrSMSTel_BASE(GetUsrSMSTel_BASERt pRt) {
            GetUsrSMSTel_BASERp _rp = new GetUsrSMSTel_BASERp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetUsrSMSTel_BASE(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GeteSettleTranAdditionalFeeRp GeteSettleTranAdditionalFee(GeteSettleTranAdditionalFeeRt pRt) {
            GeteSettleTranAdditionalFeeRp _rp = new GeteSettleTranAdditionalFeeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GeteSettleTranAdditionalFee(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetUserRp SetUser(SetUserRt pRt) {
            SetUserRp _rp = new SetUserRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _info.SetUser(pRt, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public GetCheckActionAuthorityRp GetCheckActionAuthority(GetCheckActionAuthorityRt pRt) {
            GetCheckActionAuthorityRp _rp = new GetCheckActionAuthorityRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCheckActionAuthority(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentByAgentCodeUCRp GetAgentByAgentCodeUC(GetAgentByAgentCodeUCRt pRt) {
            GetAgentByAgentCodeUCRp _rp = new GetAgentByAgentCodeUCRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.mAgentData = _info.GetAgentByAgentCodeUC(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mAgentData = null;
            }

            return _rp;
        }

        public GetAgentFurtherInfoByAgentCodeUCRp GetAgentFurtherInfoByAgentCodeUC(GetAgentFurtherInfoByAgentCodeUCRt pRt) {
            GetAgentFurtherInfoByAgentCodeUCRp _rp = new GetAgentFurtherInfoByAgentCodeUCRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.mAgentFurtherData = _info.GetAgentFurtherInfoByAgentCodeUC(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.mAgentFurtherData = null;
            }

            return _rp;
        }

        public GetSettlePeriodListRp GetSettlePeriodList(GetSettlePeriodListRt pRt) {
            GetSettlePeriodListRp _rp = new GetSettlePeriodListRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSettlePeriodList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetTransferCentreRp SetTransferCentre(SetTransferCentreRt pRt) {
            SetTransferCentreRp _rp = new SetTransferCentreRp();
            string _GUID = pRt.pGUID;
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetTransferCentre(pRt, ref _GUID, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wGUID = _GUID;

                // Special Handle for Easybet FundIn
                EasyBetFundInProcess(_rp, pRt, pRt.pTryRun, _GUID);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        private void EasyBetFundInProcess(SetTransferCentreRp rp, SetTransferCentreRt pRt, char pTryRun, string pGUID) {
            string _msg = "";
            int? _ErrCode = 0;
            try {
                // Special Handle for Easybet FundIn
                if (rp.ErrCode == 0 && pRt.pTransferModelExtend != null && pTryRun == 'N' && pGUID != "") {
                    BaseInfo _info = new BaseInfo();

                    if (pRt.pTransferModelExtend.wEasybetData != null) {
                        long _telebetTranRowID = 0;
                        _info.SetTelebetTranDtl_Base(pRt.pTransferModelExtend.wEasybetData.wTelebetTranDtlRowID, pGUID, ref _telebetTranRowID, ref _ErrCode, ref _msg);

                        if (_ErrCode == 0 && string.IsNullOrEmpty(_msg)) {
                            List<GetTelebetTranLstResult> _lst = new List<GetTelebetTranLstResult>();
                            _lst = _info.GetTelebetTranLst_Base(_telebetTranRowID, ref _msg);
                            if (_lst.Any()) {
                                _lst.FirstOrDefault().wSysStage = "202";

                                _info.SetTelebetTran(_lst.FirstOrDefault(), ref _ErrCode, ref _msg);

                                SCMv2APIRespModel _v2RespModel = new SCMv2APIRespModel();
                                _v2RespModel = _info.CallPreFundInComplete_EasyBet(pRt.pTransferModelExtend.wEasybetData.wTelebetTranDtlRowID, _lst.FirstOrDefault());
                                if (_v2RespModel.errCd == 0) {
                                    _lst.FirstOrDefault().wSysStage = "203";
                                    _lst.FirstOrDefault().wSessionID = _v2RespModel.memberSessionId ?? 0;

                                    _info.SetTelebetTranAndDtl(pRt.pTransferModelExtend.wEasybetData.wTelebetTranDtlRowID, _telebetTranRowID, _v2RespModel, _lst.FirstOrDefault(), ref _ErrCode, ref _msg);

                                }
                            }
                        }
                    }

                    if (pRt.pTransferModelExtend.FlowCd == "SCMv3_APlay" || pRt.pTransferModelExtend.FlowCd == "SCMv3_BPlay") {
                        List<TelebetTranDtlFundInRefModel> _tmpTelebetTranDtlFundInRefLst = new List<TelebetTranDtlFundInRefModel>();
                        _tmpTelebetTranDtlFundInRefLst.Add(new TelebetTranDtlFundInRefModel {
                            TelebetTranDtlRID = pRt.pTransferModelExtend.TelebetTranDtlRowID,
                            ActionType = pRt.pTransferModelExtend.ActionType,
                            AdmissionID = 0,//在sp處理了
                            UUID = pGUID,
                            RecordState = "I",
                            UpdBy = pRt.pTransferModel.wUpdBy ?? 0,
                            UpdDT = DateTime.Now
                        });
                        List<ChipTranMappingModel> _tmpBPlayMappingLst = new List<ChipTranMappingModel>();
                        if (pRt.pTransferModelExtend.FlowCd == "SCMv3_BPlay" && pRt.pTransferModelExtend.FinancialTranType == "CHIPB" || pRt.pTransferModelExtend.FinancialTranType == "CHIPI") {
                            foreach (var item in rp.wLst.Where(s => s.wIsInternalTran == 'N' && s.wPrtPage == 1)) {
                                _tmpBPlayMappingLst.Add(new ChipTranMappingModel() {
                                    RowID = 0,
                                    ChipTranRid = item.RowID ?? 0,
                                    RecType = pRt.pTransferModelExtend.FinancialTranType == "CHIPB" ? "BPLAY" : "BPLAY_B",
                                    RefRid = pRt.pTransferModelExtend.BPlayRefRowID,
                                    RefNo = pRt.pTransferModelExtend.BPlayRefNo,
                                    RecordState = "I"
                                });
                            }
                        }
                        SCMv3TeleBetApprovalFundInCompleteRt _scmv3TeleBetApprovalFundInCompleteRt = new SCMv3TeleBetApprovalFundInCompleteRt();
                        _scmv3TeleBetApprovalFundInCompleteRt.pTelebetTranDtlRID = pRt.pTransferModelExtend.TelebetTranDtlRowID;
                        _scmv3TeleBetApprovalFundInCompleteRt.pTelebetTranDtlFundInRefLst = _tmpTelebetTranDtlFundInRefLst;
                        _scmv3TeleBetApprovalFundInCompleteRt.pChipTranMapping = _tmpBPlayMappingLst;
                        _scmv3TeleBetApprovalFundInCompleteRt.pIsFundInComplete = pRt.pTransferModelExtend.IsFundInComplete;
                        _scmv3TeleBetApprovalFundInCompleteRt.bMainCompNo = pRt.pTransferModel.wCompNo;
                        _scmv3TeleBetApprovalFundInCompleteRt.pUpdBy = pRt.pTransferModel.wUpdBy ?? 0;
                        _info.SCMv3TeleBetApprovalFundInComplete(_scmv3TeleBetApprovalFundInCompleteRt, ref _ErrCode, ref _msg);
                    } else if (pRt.pTransferModelExtend.FlowCd == "SCMv3_EasyBet") {
                        SCMv3EasyBetApprovalFundInCompleteRt _scmv3EasyBetApprovalFundInCompleteRt = new SCMv3EasyBetApprovalFundInCompleteRt();
                        _scmv3EasyBetApprovalFundInCompleteRt.pTelebetTranDtlRID = pRt.pTransferModelExtend.TelebetTranDtlRowID;
                        _scmv3EasyBetApprovalFundInCompleteRt.pUUIDChipB = pRt.pTransferModelExtend.ActionType == "CHIPB" ? pGUID : string.Empty;
                        _scmv3EasyBetApprovalFundInCompleteRt.pUUIDMarker = pRt.pTransferModelExtend.ActionType == "MARKER" ? pGUID : string.Empty;
                        _scmv3EasyBetApprovalFundInCompleteRt.pTelebetWalletTranRID = pRt.pTransferModelExtend.wTelebetWalletRowID;
                        _scmv3EasyBetApprovalFundInCompleteRt.pIsFundInComplete = pRt.pTransferModelExtend.IsFundInComplete;
                        _scmv3EasyBetApprovalFundInCompleteRt.bMainCompNo = pRt.pTransferModel.wCompNo;
                        _scmv3EasyBetApprovalFundInCompleteRt.pUpdBy = pRt.pTransferModel.wUpdBy ?? 0;
                        _info.SCMv3EasyBetApprovalFundInComplete(_scmv3EasyBetApprovalFundInCompleteRt, ref _ErrCode, ref _msg);
                    } else if (pRt.pTransferModelExtend.FlowCd == "MTBEasyBetRequest") {
                        MTBEasyBetApprovalFundInCompleteRt _mtbEasyBetApprovalFundInCompleteRt = new MTBEasyBetApprovalFundInCompleteRt();
                        _mtbEasyBetApprovalFundInCompleteRt.pTelebetTranDtlRID = pRt.pTransferModelExtend.TelebetTranDtlRowID;
                        _mtbEasyBetApprovalFundInCompleteRt.pUUID = pGUID;
                        _mtbEasyBetApprovalFundInCompleteRt.bMainCompNo = pRt.pTransferModel.wCompNo;
                        _mtbEasyBetApprovalFundInCompleteRt.pUpdBy = pRt.pTransferModel.wUpdBy ?? 0;
                        _info.MTBEasyBetApprovalFundInComplete(_mtbEasyBetApprovalFundInCompleteRt, ref _ErrCode, ref _msg);

                    } else if (pRt.pTransferModelExtend.FlowCd == "EasyBetWallet_V3") {
                        SetProcessTelebetWalletTranCompleteRt _setProcessTelebetWalletTranCompleteRt = new SetProcessTelebetWalletTranCompleteRt();
                        _setProcessTelebetWalletTranCompleteRt.pUUIDChipB = pRt.pTransferModelExtend.ActionType == "CHIPB" ? pGUID : string.Empty;
                        _setProcessTelebetWalletTranCompleteRt.pUUIDMarker = pRt.pTransferModelExtend.ActionType == "MARKER" ? pGUID : string.Empty;
                        _setProcessTelebetWalletTranCompleteRt.pTelebetWalletTranRID = pRt.pTransferModelExtend.wTelebetWalletRowID;
                        _setProcessTelebetWalletTranCompleteRt.bMainCompNo = pRt.pTransferModel.wCompNo;
                        _setProcessTelebetWalletTranCompleteRt.pUpdBy = pRt.pTransferModel.wUpdBy ?? 0;
                        _info.SetProcessTelebetWalletTranComplete(_setProcessTelebetWalletTranCompleteRt, ref _ErrCode, ref _msg);
                    } else if (pRt.pTransferModelExtend.FlowCd == "POKERCENTREDTL" || pRt.pTransferModelExtend.FlowCd == "POKERAGENTROLLLST") {
                        SetPokerTranCentreResponseRt rt = new SetPokerTranCentreResponseRt() {
                            pRowID = pRt.pTransferModelExtend.PokerTranCentreRowID,
                            pRecType = pRt.pTransferModelExtend.RecType,
                            pUUID = pGUID,
                            pAgentCodeIn = pRt.pTransferModel.wAgentCodeIn,
                            pCardCode = pRt.pTransferModelExtend.CardCode,
                            pUpdBy = pRt.pTransferModel.wUpdBy ?? 0,
                            bMainCompNo = pRt.pTransferModel.wCompNo
                        };
                        _info.SetPokerTranCentreResponse(rt, ref _ErrCode, ref _msg);
                    } else if (pRt.pTransferModelExtend.FlowCd == "AGENTPROFILEHOLDCHIPTRANLST") {
                        SetProcessAgentProfileHoldChipTranStatusRt _rt = new SetProcessAgentProfileHoldChipTranStatusRt() {
                            CapitalTranRefNo = pRt.pTransferModelExtend.RefNo,
                            UUID = pGUID,
                            bMainCompNo = pRt.pTransferModel.wCompNo
                            //FreezeType = pRt.pTransferModelExtend.RecType == "DEPOSIT" ? "F" : "U",
                            //ConfirmBy = pRt.pTransferModel.wUpdBy ?? 0,
                            //ConfirmCompNo = pRt.pTransferModel.wCompNo
                        };

                        _info.SetProcessAgentProfileHoldChipTranStatus(_rt, ref _ErrCode, ref _msg);
                    }
                }
            } catch (Exception _ex) {

            }
        }

        public GetCustomerUCRp GetCustomerUC(GetCustomerUCRt pRt) {
            GetCustomerUCRp _rp = new GetCustomerUCRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wCustomerLst = _info.GetCustomer_UserControl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wCustomerLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wCustomerLst = null;
            }

            return _rp;
        }

        public GetSMSHistoryBySMSTypeRp GetSMSHistoryBySMSType(GetSMSHistoryBySMSTypeRt pRt) {
            GetSMSHistoryBySMSTypeRp _rp = new GetSMSHistoryBySMSTypeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSMSHistoryBySMSType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;



            return _rp;
        }

        #region use fileServer

        /*        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
                    SetDocumentRp _rp = new SetDocumentRp();
                    string _msg = String.Empty;
                    int? _ErrCode = 0;
                    try {
                        BaseInfo _info = new BaseInfo();
                        FileServerHelper fileServerHelper = new FileServerHelper();
                        if (fileServerHelper.TestConnectFileServer(ref _msg)) {
                            _rp.wLst = _info.SetDocument(pRt, ref _ErrCode, ref _msg);
                            _rp.wRecordCount = _rp.wLst.Count;
                            _rp.ErrCode = _ErrCode;
                            _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                            if (pRt.bActionType == 'I') {
                                for (int i = 0; i < pRt.pDocumentModel.Count; i++) {
                                    fileServerHelper.WriteFileToFileServer(pRt.pDocumentModel[0].wCategory, pRt.pDocumentModel[0].wRefRID.ToString(), pRt.pDocumentModel[0].wType,
                                        (long)_rp.wLst[0].RowID, pRt.pDocumentModel[0].wDocExt, pRt.pByteFile);
                                }
                            }
                        }
                        else {
                            _rp.msg = _msg ?? "";
                        }
                    }
                    catch (Exception _ex) {
                        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                        _rp.wLst = null;
                    }

                    return _rp;
                }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt)
        {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            string _msg = String.Empty;

            try
            {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByCategoryType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                for (int i = 0; i < _rp.wRecordCount; i++)
                {
                    FileServerHelper fileServerHelper = new FileServerHelper();
                    byte[] byteFile = fileServerHelper.ReadFileFromFileServer(_rp.wLst[i].wCategory, _rp.wLst[i].wRefRID.ToString(), _rp.wLst[i].wType,
                        (long)_rp.wLst[i].RowID, _rp.wLst[i].wDocExt);
                    _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                    _rp.wByteFileLst.Add(byteFile);
                }
            }
            catch (Exception _ex)
            {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt)
        {
            GetDocumentByRowIDRp _rp = new GetDocumentByRowIDRp();
            string _msg = String.Empty;

            try
            {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                for (int i = 0; i < _rp.wRecordCount; i++)
                {
                    FileServerHelper fileServerHelper = new FileServerHelper();
                    byte[] byteFile = fileServerHelper.ReadFileFromFileServer(_rp.wLst[i].wCategory, _rp.wLst[i].wRefRID.ToString(), _rp.wLst[i].wType,
                        (long)_rp.wLst[i].RowID, _rp.wLst[i].wDocExt);
                    _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                    _rp.wByteFileLst.Add(byteFile);
                }
            }
            catch (Exception _ex)
            {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }*/

        #endregion use fileServer

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            SetDocumentRp _rp = new SetDocumentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetDocument(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDocumentWithAgentContractRp SetDocumentWithAgentContract(SetDocumentWithAgentContractRt pRt) {
            SetDocumentWithAgentContractRp _rp = new SetDocumentWithAgentContractRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetDocumentWithAgentContract(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetDocumentByCategoryTypeRp GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt) {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByCategoryType(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
                //if (_rp.wLst.Count > 0) {
                //foreach (GetDocumentByCategoryTypeResult wResult in _rp.wLst) {
                //    Binary bin = wResult.wFileData;
                //    _rp.wByteFileLst.Add(bin.ToArray());
                //}
                //}
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            GetDocumentByRowIDRp _rp = new GetDocumentByRowIDRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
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
            }

            return _rp;
        }

        public GetAgentInfoForRollingUCRp GetAgentInfoForRolling(GetAgentInfoForRollingUCRt pRt) {
            GetAgentInfoForRollingUCRp _rp = new GetAgentInfoForRollingUCRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentInfoForRollingUC(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentByAgentCodeRp GetAgentByAgentCode(GetAgentByAgentCodeUCRt pRt) {
            var _rp = new RollsMary.Wcf.ResponseModels.Base.GetAgentByAgentCodeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentByAgentCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAgentLockRp SetAgentLock(SetAgentLockRt pRt) {
            SetAgentLockRp _rp = new SetAgentLockRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetAgentLock(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentLock_ByRowIDRp GetAgentLock_ByRowID(GetByRowIdRt_Base pRt) {
            GetAgentLock_ByRowIDRp _rp = new GetAgentLock_ByRowIDRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentLock_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIVRAuthPersonRp GetIVRAuthPerson(GetIVRAuthPersonRt pRt) {
            GetIVRAuthPersonRp _rp = new GetIVRAuthPersonRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetIVRAuthPerson(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgent_ByKeyRp_Base GetAgent_ByKey(GetByAgentCodeIn_Base pRt) {
            GetAgent_ByKeyRp_Base _rp = new GetAgent_ByKeyRp_Base();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgent_ByKey(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAgentRp_Base SetAgent(SetAgentRt_Base pRt) {
            SetAgentRp_Base _rp = new SetAgentRp_Base();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetAgent(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPrintoutAlignLstRp GetPrintoutAlignLst(GetPrintoutAlignLstRt pRt) {
            GetPrintoutAlignLstRp _rp = new GetPrintoutAlignLstRp();
            try {
                BaseInfo _info = new BaseInfo();
                _rp.m_lst = _info.GetPrintoutAlignLst(pRt);
                _rp.msg = "OK";
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.m_lst = null;
                RollsMary.Data.AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentTreeRp GetAgentTree(GetAgentTreeRt_Base pRt) {
            GetAgentTreeRp _rp = new GetAgentTreeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentTree(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetExpTranCard_ByRowIDRp GetExpTranCard_ByRowId(GetByRowIdRt_Base pRt) {
            GetExpTranCard_ByRowIDRp _rp = new GetExpTranCard_ByRowIDRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetExpTranCard_ByRowId(pRt, ref _msg);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        //public string SetProcessSMS(RollsMary.Data.RequestModels.SMS.SetProcessSMSRt pRt) {
        //    string _rtnList = string.Empty;
        //    int? pErrCode = 0;
        //    string _msg = string.Empty;
        //    try {
        //        RollsMary.Data.Infos.SMS.SMSInfo _info = new RollsMary.Data.Infos.SMS.SMSInfo();
        //        _rtnList = _info.SetProcessSMS(pRt, ref pErrCode, ref _msg);
        //    }
        //    catch (Exception _ex) {
        //        _rtnList = (_ex.Message ?? "") + (_msg ?? "");
        //    }
        //    return _rtnList;
        //}

        public SetPrintoutAlignRp SetPrintoutAlign(SetPrintoutAlignRt pRt) {
            SetPrintoutAlignRp _rp = new SetPrintoutAlignRp();
            string pMsg = string.Empty;
            int? pErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _info.SetPrintoutAlign(pRt, ref pErrCode, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                _rp.ErrCode = pErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public OnlyMsgRp_Base SetUsr(SetUsrRt pRt) {
            OnlyMsgRp_Base _rp = new OnlyMsgRp_Base();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _info.SetUsr(pRt, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public GenStaffCardActCodeRp GenStaffCardActCode(GenStaffCardActCodeRt pRt) {
            GenStaffCardActCodeRp _rp = new GenStaffCardActCodeRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wActCode = _info.GenStaffCardActCode(pRt, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public GetMUserByUsrIdRp GetMUserByUsrId(GetMUserByUsrIdRt pRt) {
            GetMUserByUsrIdRp _rp = new GetMUserByUsrIdRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.m_lst = _info.GetMUserByUsrId(pRt, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public GetCustomerByTelbCustIdOrRIdRp GetCustomerByTelbCustIdOrRId(GetCustomerByTelbCustIdOrRIdRt pRt) {
            GetCustomerByTelbCustIdOrRIdRp _rp = new GetCustomerByTelbCustIdOrRIdRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCustomerByTelbCustIdOrRId(pRt, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetFunctionFilterRp GetFunctionFilter(GetFunctionFilterRt pRt) {
            GetFunctionFilterRp _rp = new GetFunctionFilterRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetFunctionFilter(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetFunctionFilterRp SetFunctionFilter(SetFunctionFilterRt pRt) {
            SetFunctionFilterRp _rp = new SetFunctionFilterRp();
            string pMsg = string.Empty;
            int? pErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _info.SetFunctionFilter(pRt, ref pErrCode, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                _rp.ErrCode = pErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public SetUserEnquiryLogRp SetUserEnquiryLog(SetUserEnquiryLogRt pRt) {
            SetUserEnquiryLogRp _rp = new SetUserEnquiryLogRp();
            string pMsg = string.Empty;
            int? pErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _info.SetUserEnquiryLog(pRt, ref pErrCode, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                _rp.ErrCode = pErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public GetAgentRelationRp GetAgentRelation(GetAgentRelationRt pRt) {
            GetAgentRelationRp _rp = new GetAgentRelationRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentRelation(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentRelation_DisplayRp GetAgentRelation_Display(GetAgentRelationRt pRt) {
            GetAgentRelation_DisplayRp _rp = new GetAgentRelation_DisplayRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentRelation_Display(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetAgentRelationRp SetAgentRelation(SetAgentRelationRt pRt) {
            SetAgentRelationRp _rp = new SetAgentRelationRp();
            string pMsg = string.Empty;
            int? pErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _info.SetAgentRelation(pRt, ref pErrCode, ref pMsg);
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
                _rp.ErrCode = pErrCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (pMsg ?? "");
            }
            return _rp;
        }

        public GetAgentLabelRp GetAgentLabel(GetAgentLabelRt pRt) {
            GetAgentLabelRp _rp = new GetAgentLabelRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentLabel(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentRemarkHistoryRp GetAgentRemarkHistoryList(GetAgentRemarkHistoryRt rt) {
            GetAgentRemarkHistoryRp _rp = new GetAgentRemarkHistoryRp();
            try {
                string _msg = String.Empty;
                BaseInfo _info = new BaseInfo();

                _rp.mLst = _info.GetAgentRemarkHistoryList(rt.pAgentCodeIn, rt.pUserRid, rt.pCompNo, rt.pForFunc, rt.pLocation, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam = ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentRemarkHis", _re, _exParam);
                _rp.msg = _re.Message;
                _rp.mLst = null;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "RollsMaryService_GetAgentRemarkHis", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
                _rp.mLst = null;
            }
            return _rp;
        }

        public GetFlowSetRp GetFlowSet(GetFlowSetRt pRt) {
            GetFlowSetRp _rp = new GetFlowSetRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetFlowSet(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetDataTableRp_Base GetFlowData(GetFlowDataRt pRt) {
            GetDataTableRp_Base _rp = new GetDataTableRp_Base();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetFlowData(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetCardCodeRp GetCardCode(GetCardCodeRt pRt) {
            GetCardCodeRp _rp = new GetCardCodeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCardCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTransferAllTranRp GetTransferAllTran(GetByGUIDRt pRt) {
            GetTransferAllTranRp _rp = new GetTransferAllTranRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetTransferAllTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetTransferAllTran_PrintRp GetTransferAllTran_Print(GetByGUIDRt pRt) {
            GetTransferAllTran_PrintRp _rp = new GetTransferAllTran_PrintRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetTransferAllTran_Print(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIOUTran_Base_GroupIOURp GetIOUTran_Base_GroupIOU(GetIOUTran_Base_GroupIOURt pRt) {
            GetIOUTran_Base_GroupIOURp _rp = new GetIOUTran_Base_GroupIOURp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetIOUTran_Base_GroupIOU(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region Base Print Service

        public ResponseModels.GetByRowIdRp<GetIOUTran_Base_ByRowIDResult> GetIOUTran_Base_ByRowID(GetByRowIdRt_Base pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetIOUTran_Base_ByRowIDResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetIOUTran_Base_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public ResponseModels.GetByRowIdRp<GetChipTran_Base_ByRowIDResult> GetChipTran_Base_ByRowID(GetByRowIdRt_Base pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetChipTran_Base_ByRowIDResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetChipTran_Base_RowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetChipTran_Base_ByGuidRp GetChipTran_Base_ByGuid(GetChipTran_Base_ByGuidRt pRt) {
            var _rp = new GetChipTran_Base_ByGuidRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                GetChipTran_Base_ByGuidResult _rtn = _info.GetChipTran_Base_ByGuid(pRt, ref _msg);

                _rp.wSumCashChip = _rtn.wSumCashChip ?? 0;
                _rp.wGrpTotAmt_Cash = _rtn.wGrpTotAmt_Cash ?? 0;
                _rp.wLocGrpTotAmt_Cash = _rtn.wLocGrpTotAmt_Cash ?? 0;

                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wSumCashChip = 0;
            }
            return _rp;
        }

        public ResponseModels.GetByRowIdRp<GetCapitalTran_Base_ByRowIDResult> GetCapitalTran_Base_ByRowID(GetByRowIdRt_Base pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetCapitalTran_Base_ByRowIDResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetCapitalTran_Base_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public ResponseModels.GetByRowIdRp<GetSpecialIOUTran_Base_ByRowIDResult> GetSpecialIOUTran_Base_ByRowID(GetByRowIdRt_Base pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetSpecialIOUTran_Base_ByRowIDResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetSpecialIOUTran_Base_ByRowID(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public ResponseModels.GetByRowIdRp<GetIOUTran_Base_RptAustResult> GetIOUTran_Base_RptAust(GetIOUTran_Base_RptAustRt pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetIOUTran_Base_RptAustResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetIOUTran_Base_RptAust(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public ResponseModels.GetByRowIdRp<GetIOUTran_Base_PrintDataResult> GetIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetIOUTran_Base_PrintDataResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetIOUTran_Base_PrintData(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public ResponseModels.GetByRowIdRp<GetSpecialIOUTran_Base_PrintDataResult> GetSpecialIOUTran_Base_PrintData(GetIOUTran_Base_PrintDataRt pRt) {
            var _rp = new ResponseModels.GetByRowIdRp<GetSpecialIOUTran_Base_PrintDataResult>();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetSpecialIOUTran_Base_PrintData(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }
            return _rp;
        }

        public GetFoodDrinkBalSummaryRp GetFoodDrinkBalSummary(GetFoodDrinkBalSummaryRt pRt) {
            GetFoodDrinkBalSummaryRp _rp = new GetFoodDrinkBalSummaryRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetFoodDrinkBalSummary(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetFoodDrinkBalSummary_V2Rp GetFoodDrinkBalSummary_V2(GetFoodDrinkBalSummary_V2Rt pRt) {
            GetFoodDrinkBalSummary_V2Rp _rp = new GetFoodDrinkBalSummary_V2Rp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetFoodDrinkBalSummary_V2(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSettleTranCommSummaryRp GetSettleTranCommSummary(GetSettleTranCommSummaryRt pRt) {
            GetSettleTranCommSummaryRp _rp = new GetSettleTranCommSummaryRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSettleTranCommSummary(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentPointAndCommByYearMthRp GetAgentPointAndCommByYearMth(GetAgentPointAndCommByYearMthRt pRt) {
            GetAgentPointAndCommByYearMthRp _rp = new GetAgentPointAndCommByYearMthRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentPointAndCommByYearMth(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #endregion Base Print Service

        public SetTransferCentreRollBackRp SetTransferCentreRollBack(SetTransferCentreRollBackRt pRt) {
            SetTransferCentreRollBackRp _rp = new SetTransferCentreRollBackRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wRollBackLst = _info.SetTransferCentreRollBack(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wRollBackLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wRollBackLst = null;
            }

            return _rp;
        }

        public GetAccountingSummaryValuesRp GetAccountingSummaryValues(GetAccountingSummaryValuesRt pRt) {
            GetAccountingSummaryValuesRp _rp = new GetAccountingSummaryValuesRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAccountingSummaryValues(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetBaseExcelExportRp GetBaseExcelExport(GetBaseExcelExportRt rt) {
            GetBaseExcelExportRp _rp = new GetBaseExcelExportRp();
            try {
                RollsMary.Data.Infos.ReportInfo _ri = new RollsMary.Data.Infos.ReportInfo();
                _rp.pData = _ri.GetExcelReport(rt.wReportToken);
                _rp.msg = "OK";
            } catch (RequestException _re) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                if (string.IsNullOrWhiteSpace(_re.errorLog))
                    _exParam += ",@ip=" + _re.errorLog;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "BaseService_ExcelExport", _re, _exParam);
                _rp.msg = _re.Message;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "BaseService_ExcelExport", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
                _rp.msgInfo = AcsUtils.GetExceptionMsg(_ex);
            }
            return _rp;
        }

        public GenBaseAccessTokenRp GenBaseAccessToken(GenBaseAccessTokenRt rt) {
            GenBaseAccessTokenRp _rp = new GenBaseAccessTokenRp();
            try {
                if (string.IsNullOrEmpty(rt.pParam)) {
                    throw new RequestException(ResultMsg.err_PARAMETER_ERROR.ToString());
                }
                RollsMary.Data.Infos.UtilInfo _info = new RollsMary.Data.Infos.UtilInfo();
                string _msg = string.Empty;
                //為了用Report的，這里new一個
                Data.RequestModels.GenAccessTokenRt _rt = new Data.RequestModels.GenAccessTokenRt();
                _rt.bUsrId = rt.bUsrId;
                _rt.pParam = rt.pParam;
                _rt.bIp = rt.bIp;
                _rp.bToken = _info.GenAccessToken(_rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

                return _rp;
            } catch (Exception _ex) {
                string _exParam = string.Format("@rt={0}", JsonConvert.SerializeObject(rt));
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), "BaseService_GenAccessToken", _ex, _exParam);
                _rp.msg = ResultMsg.err_SYSTEM_ERROR.ToString();
            }
            return _rp;
        }

        public GetAgentCreditLabelRp GetAgentCreditLabel(GetAgentCreditLabelRt pRt) {
            GetAgentCreditLabelRp _rp = new GetAgentCreditLabelRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentCreditLabel(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleTranDtlSumDeduct_BaseRp GetSettleTranDtlSumDeduct_Base(GetSettleTranDtlSumDeduct_BaseRt pRt) {
            GetSettleTranDtlSumDeduct_BaseRp _rp = new GetSettleTranDtlSumDeduct_BaseRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSettleTranDtlSumDeduct_Base(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSettleTranDtlSumPointExpDtl_BaseRp GetSettleTranDtlSumPointExpDtl_Base(GetSettleTranDtlSumPointExpDtl_BaseRt pRt) {
            GetSettleTranDtlSumPointExpDtl_BaseRp _rp = new GetSettleTranDtlSumPointExpDtl_BaseRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSettleTranDtlSumPointExpDtl_Base(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        #region 查數易-->戶口過期次數&累計轉碼月份顯示

        public GetAgentSummaryCredit_OverdueCntRp GetAgentSummaryCredit_OverdueCnt(GetAgentSummaryCredit_OverdueCntRt pRt) {
            GetAgentSummaryCredit_OverdueCntRp _rp = new GetAgentSummaryCredit_OverdueCntRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_OverdueCnt(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_IOUPenalty_V2Rp GetAgentSummaryCredit_IOUPenalty_V2(GetAgentSummaryCredit_IOUPenalty_V2Rt pRt) {
            GetAgentSummaryCredit_IOUPenalty_V2Rp _rp = new GetAgentSummaryCredit_IOUPenalty_V2Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_IOUPenalty_V2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummary_RollingMonthLstRp GetAgentSummary_RollingMonthLst(GetAgentSummary_RollingMonthLstRt pRt) {
            GetAgentSummary_RollingMonthLstRp _rp = new GetAgentSummary_RollingMonthLstRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummary_RollingMonthLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }

            return _rp;
        }

        #endregion 查數易-->戶口過期次數&累計轉碼月份顯示

        #region CRM

        public GetAgentAuthList_ByAgentCodeInRp GetAgentAuthList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt) {
            GetAgentAuthList_ByAgentCodeInRp _rp = new GetAgentAuthList_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSubLevelList_ByAgentCodeInRp GetAgentSubLevelList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt) {
            GetAgentSubLevelList_ByAgentCodeInRp _rp = new GetAgentSubLevelList_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSubLevelList_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentCustomerList_ByAgentCodeInRp GetAgentCustomerList_ByAgentCodeIn(GetByAgentCodeIn_Base pRt) {
            GetAgentCustomerList_ByAgentCodeInRp _rp = new GetAgentCustomerList_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentCustomerList_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        //public GetAgentRollRankRp GetAgentRollRank(GetAgentRollRankRt pRt) {
        //    GetAgentRollRankRp _rp = new GetAgentRollRankRp();
        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAgentRollRank(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAgentRollingFlowRp GetAgentRollingFlow(GetAgentRollingFlowRt pRt) {
        //    GetAgentRollingFlowRp _rp = new GetAgentRollingFlowRp();
        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAgentRollingFlow(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAgentCustWLSettleInstantRp GetAgentCustWLSettleInstant(GetAgentCustWLSettleInstantRt pRt) {
        //    GetAgentCustWLSettleInstantRp _rp = new GetAgentCustWLSettleInstantRp();
        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAgentCustWLSettleInstant(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAgentIOURp GetAgentIOU(GetAgentIOURt pRt) {
        //    GetAgentIOURp _rp = new GetAgentIOURp();
        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAgentIOU(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAgentCreditRp GetAgentCredit(GetAgentCreditRt pRt) {
        //    GetAgentCreditRp _rp = new GetAgentCreditRp();
        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAgentCredit(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        //public GetAgentTypeCRMDashRp GetAgentTypeCRMDash(GetAgentTypeCRMDashRt pRt) {
        //    GetAgentTypeCRMDashRp _rp = new GetAgentTypeCRMDashRp();
        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAgentTypeCRMDash(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        #endregion CRM

        #region Credit Summary 唱M

        public GetAgentSummaryCredit_UpLvl_V2Rp GetAgentSummaryCredit_UpLvl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt) {
            GetAgentSummaryCredit_UpLvl_V2Rp _rp = new GetAgentSummaryCredit_UpLvl_V2Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_V2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_V3Rp GetAgentSummaryCredit_UpLvl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_UpLvl_V3Rp _rp = new GetAgentSummaryCredit_UpLvl_V3Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_V3(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }


        public GetAgentSummaryCredit_UpLvl_Dtl_V2Rp GetAgentSummaryCredit_UpLvl_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_V2Rp _rp = new GetAgentSummaryCredit_UpLvl_Dtl_V2Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_Dtl_V2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V3Rp GetAgentSummaryCredit_UpLvl_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_V3Rp _rp = new GetAgentSummaryCredit_UpLvl_Dtl_V3Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_Dtl_V3(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRt pRt) {
            GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp _rp = new GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldCommRp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_UpLvl_Dtl_V3_HoldComm(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }



        public GetAgentSummaryCredit_Dtl_V2Rp GetAgentSummaryCredit_Dtl_V2(GetAgentSummaryCredit_UpLvl_Dtl_V2Rt pRt) {
            GetAgentSummaryCredit_Dtl_V2Rp _rp = new GetAgentSummaryCredit_Dtl_V2Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_Dtl_V2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentSummaryCredit_Dtl_V3Rp GetAgentSummaryCredit_Dtl_V3(GetAgentSummaryCredit_UpLvl_Dtl_V3Rt pRt) {
            GetAgentSummaryCredit_Dtl_V3Rp _rp = new GetAgentSummaryCredit_Dtl_V3Rp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_Dtl_V3(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }




        public GetAgentSummaryCredit_FreezeDtlRp GetAgentSummaryCredit_FreezeDtl(GetAgentSummaryCredit_FreezeDtlRt pRt) {
            GetAgentSummaryCredit_FreezeDtlRp _rp = new GetAgentSummaryCredit_FreezeDtlRp();
            string _msg = string.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryCredit_FreezeDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMthEndFxRateRp GetMthEndFxRate(GetMthEndFxRateRt pRt) {
            GetMthEndFxRateRp _rp = new GetMthEndFxRateRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMthEndFxRate(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetMthEndFxRateRp SetMthEndFxRate(SetMthEndFxRateRt pRt) {
            SetMthEndFxRateRp _rtn = new SetMthEndFxRateRp();

            int? _ErrCode = 0;
            string _msg = String.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rtn.wLst = _info.SetMthEndFxRate(pRt, ref _ErrCode, ref _msg);
                _rtn.wRecordCount = _rtn.wLst.Count;
                _rtn.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rtn.ErrCode = _ErrCode;
            } catch (Exception _ex) {
                _rtn.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rtn.wLst = null;
            }
            return _rtn;
        }

        public GetCentroidPersonCheckHTMLRp GetCentroidPersonCheckHTML(GetCentroidPersonCheckHTMLRt pRt) {
            //GetCentroidPersonCheckHTMLRp _rp = new GetCentroidPersonCheckHTMLRp();
            string _msg = string.Empty;
            GetCentroidPersonCheckHTMLRp _rtn = new GetCentroidPersonCheckHTMLRp();
            try {
                BaseInfo _info = new BaseInfo();
                _rtn.wHTMLStr = _info.GetCentroidPersonCheckHTML(pRt, ref _msg);
                _rtn.msg = _msg;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = _ex.Message;
            }
            return _rtn;
        }

        public GetHtmlRp GetHtml(GetHtmlRt pRt) {
            string _msg = string.Empty;
            GetHtmlRp _rtn = new GetHtmlRp();
            try {
                BaseInfo _info = new BaseInfo();
                _rtn.HtmlStr = _info.GetHtml(pRt, ref _msg);
                _rtn.msg = _msg;
            } catch (Exception _ex) {
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
                _rtn.msg = _ex.Message;
            }
            return _rtn;
        }

        #endregion Credit Summary 唱M

        public GetAgentLock_ByAgentActionRp GetAgentLock_ByAgentAction(GetAgentLock_ByAgentActionRt pRt) {
            GetAgentLock_ByAgentActionRp _rp = new GetAgentLock_ByAgentActionRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentLock_ByAgentAction(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetDeptCommunicationListRp GetDeptCommunicationList(GetDeptCommunicationListRt pRt) {
            GetDeptCommunicationListRp _rp = new GetDeptCommunicationListRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDeptCommunicationList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDeptCommunicationRp SetDeptCommunication(SetDeptCommunicationRt pRt) {
            SetDeptCommunicationRp _rp = new SetDeptCommunicationRp();
            string _msg = String.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetDeptCommunication(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.ErrCode = _errCode;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentAuth_UserControlRp GetAgentAuth_UserControl(GetByAgentCodeIn_Base pRt) {
            GetAgentAuth_UserControlRp _rp = new GetAgentAuth_UserControlRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentAuth_UserControl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentReferrerUCRp GetAgentReferrerUC(GetAgentReferrerUCRt pRt) {
            GetAgentReferrerUCRp _rp = new GetAgentReferrerUCRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetAgentReferrerUC(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
            }

            return _rp;
        }

        public GetTeamList_BaseRp GetTeamList_Base(GetTeamList_BaseRt pRt) {
            GetTeamList_BaseRp _rp = new GetTeamList_BaseRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetTeamList_Base(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetTeamMemberList_BaseRp GetTeamMemberList_Base(GetTeamMemberList_BaseRt pRt) {
            GetTeamMemberList_BaseRp _rp = new GetTeamMemberList_BaseRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetTeamMemberList_Base(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUser_UserControlRp GetUser_UserControl() {
            GetUser_UserControlRp _rp = new GetUser_UserControlRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetUser_UserControl(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region Agent Auth
        public GetAgentAuthList_AgentCodeRp GetAgentAuthList_AgentCode(GetAgentAuthList_AgentCodeRt pRt) {
            GetAgentAuthList_AgentCodeRp _rp = new GetAgentAuthList_AgentCodeRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentAuthList_ByAgentCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentAuthList_ByCNameRp GetAgentAuthList_ByCName(GetAgentAuthList_ByCNameRt pRt) {
            GetAgentAuthList_ByCNameRp _rp = new GetAgentAuthList_ByCNameRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentAuthList_ByCName(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        public GetBFPointSummary_ByAgentCodeInRp GetBFPointSummary_ByAgentCodeIn(GetBFPointSummary_ByAgentCodeInRt pRt) {
            GetBFPointSummary_ByAgentCodeInRp _rp = new GetBFPointSummary_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetBFPointSummary_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMthEndCurrListRp GetMthEndCurrList(GetMthEndCurrListRt pRt) {
            GetMthEndCurrListRp _rp = new GetMthEndCurrListRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMthEndCurrList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetAgentProfileRp GetAgentProfile(GetAgentCRMBarByKeyRt pRt) {
            GetAgentProfileRp _rp = new GetAgentProfileRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentProfile(pRt, ref _msg);
                _rp.wData.wRelationAcCount = "(" + (_rp.wData.wRelationAc.Split(',').Length - 1).ToString() + ")";
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentFollowRp GetAgentFollow(GetAgentCRMBarByKeyRt pRt) {
            GetAgentFollowRp _rp = new GetAgentFollowRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }


        public GetAgentFollow_LeaderRp GetAgentFollow_Leader(GetAgentCRMBarByKeyRt pRt) {
            GetAgentFollow_LeaderRp _rp = new GetAgentFollow_LeaderRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentFollow_Leader(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentType_tagsRp GetAgentType_tags(GetAgentCRMBarByKeyRt pRt) {
            GetAgentType_tagsRp _rp = new GetAgentType_tagsRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentType_tags(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentPerformanceRp GetAgentPerformance(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPerformanceRp _rp = new GetAgentPerformanceRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentPerformance(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentPerformance_RollingRp GetAgentPerformance_Rolling(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPerformance_RollingRp _rp = new GetAgentPerformance_RollingRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentPerformance_Rolling(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }


        public GetAgentCredit_SUNCRMRp GetAgentCredit_SUNCRM(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCredit_SUNCRMRp _rp = new GetAgentCredit_SUNCRMRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentCredit_SUNCRM(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentCredit_tagsRp GetAgentCredit_tags(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCredit_tagsRp _rp = new GetAgentCredit_tagsRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentCredit_tags(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }


        public GetAgentCheckInRp GetAgentCheckIn(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckInRp _rp = new GetAgentCheckInRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentCheckIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentCheckIn_tagsRp GetAgentCheckIn_tags(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckIn_tagsRp _rp = new GetAgentCheckIn_tagsRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentCheckIn_tags(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentGamingProductsRp GetAgentGamingProducts(GetAgentCRMBarByKeyRt pRt) {
            GetAgentGamingProductsRp _rp = new GetAgentGamingProductsRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentGamingProducts(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentWinLossDtlRp GetAgentWinLossDtl(GetAgentCRMBarByKeyRt pRt) {
            GetAgentWinLossDtlRp _rp = new GetAgentWinLossDtlRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentWinLossDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentExpensesRp GetAgentExpenses(GetAgentCRMBarByKeyRt pRt) {
            GetAgentExpensesRp _rp = new GetAgentExpensesRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentExpenses(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentLastActivityRp GetAgentLastActivity(GetAgentCRMBarByKeyRt pRt) {
            GetAgentLastActivityRp _rp = new GetAgentLastActivityRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentLastActivity(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentCheckinActivitiesRp GetAgentCheckinActivities(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckinActivitiesRp _rp = new GetAgentCheckinActivitiesRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentCheckinActivities(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentCheckinActivitiesDtlRp GetAgentCheckinActivitiesDtl(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCheckinActivitiesDtlRp _rp = new GetAgentCheckinActivitiesDtlRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentCheckinActivitiesDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentFavoriteVIPHotelRp GetAgentFavoriteVIPHotel(GetAgentCRMBarByKeyRt pRt) {
            GetAgentFavoriteVIPHotelRp _rp = new GetAgentFavoriteVIPHotelRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentFavoriteVIPHotel(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentTreeViewRp GetAgentTreeView(GetAgentCRMBarByKeyRt pRt) {
            GetAgentTreeViewRp _rp = new GetAgentTreeViewRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentTreeView(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentScheduleRp GetAgentSchedule(GetAgentCRMBarByKeyRt pRt) {
            GetAgentScheduleRp _rp = new GetAgentScheduleRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentSchedule(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentCommentRp GetAgentComment(GetAgentCRMBarByKeyRt pRt) {
            GetAgentCommentRp _rp = new GetAgentCommentRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentComment(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentMeetUpRp GetAgentMeetUp(GetAgentCRMBarByKeyRt pRt) {
            GetAgentMeetUpRp _rp = new GetAgentMeetUpRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentMeetUp(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentMeetUpDtlRp GetAgentMeetUpDtl(GetAgentCRMBarByKeyRt pRt) {
            GetAgentMeetUpDtlRp _rp = new GetAgentMeetUpDtlRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentMeetUpDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentMeetUpV2Rp GetAgentMeetUpV2(GetAgentCRMBarByKeyRt pRt) {
            GetAgentMeetUpV2Rp _rp = new GetAgentMeetUpV2Rp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentMeetUpV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentPreferenceAndInterestRp GetAgentPreferenceAndInterest(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPreferenceAndInterestRp _rp = new GetAgentPreferenceAndInterestRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentPreferenceAndInterest(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentShoppingRecordRp GetAgentShoppingRecord(GetAgentCRMBarByKeyRt pRt) {
            GetAgentShoppingRecordRp _rp = new GetAgentShoppingRecordRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentShoppingRecord(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        //2019-10-24 OP#34366 [新會籍] 查數易介面內新增禮遇清單 call api 
        public BenefitToListRp GetAgentBenefitToList(GetAgentCRMBarByKeyRt pRt) {
            BenefitToListRp _rp = new BenefitToListRp();
            List<BenefitToList_Data> _BenefitToList_Data = new List<BenefitToList_Data>();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                List<RollsMary.Data.Api.ResponseModels.BenefitToList_Data> _rtnResult = new List<RollsMary.Data.Api.ResponseModels.BenefitToList_Data>();
                _rtnResult = _info.GetAgentBenefitToList(pRt, ref _msg);
                if (_rtnResult != null && _rtnResult.Count > 0) {
                    foreach (var item in _rtnResult) {
                        _BenefitToList_Data.Add(new BenefitToList_Data() {
                            id = item.id,
                            user_condition_name = item.user_condition_name,
                            user_condition_value = item.user_condition_value,
                            benefit_category = item.benefit_category,
                            benefit_type_name = item.benefit_type_name,
                            benefit_type_icon_url = item.benefit_type_icon_url,
                            count_total = (item.count_total == -1) ? Share.Resources.Lang.txtUnlimited : item.count_total.ToString(),
                            count_unused = (item.count_unused == -1) ? Share.Resources.Lang.txtUnlimited : item.count_unused.ToString(),
                            count_exchanging = item.count_exchanging,
                            count_exchanged = item.count_exchanged,
                            last_used_at = item.last_used_at
                        });
                    }
                }
                if (_BenefitToList_Data != null) {
                    _rp.wData = _BenefitToList_Data;
                }
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }
        public SUNCRM_GetAgentScheduleByDateRp SUNCRM_GetAgentScheduleByDate(SUNCRM_GetAgentScheduleByDateRt pRt) {
            SUNCRM_GetAgentScheduleByDateRp _rp = new SUNCRM_GetAgentScheduleByDateRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.SUNCRM_GetAgentScheduleByDate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public SUNCRM_GetAgentActivityDateRp SUNCRM_GetAgentActivityDate(SUNCRM_GetAgentActivityDateRt pRt) {
            SUNCRM_GetAgentActivityDateRp _rp = new SUNCRM_GetAgentActivityDateRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.SUNCRM_GetAgentActivityDate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentPreferenceAndInterestV2_MasterRp GetAgentPreferenceAndInterestV2_Master() {
            GetAgentPreferenceAndInterestV2_MasterRp _rp = new GetAgentPreferenceAndInterestV2_MasterRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentPreferenceAndInterestV2_Master(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public GetAgentPreferenceAndInterestV2_DetailsRp GetAgentPreferenceAndInterestV2_Details(GetAgentCRMBarByKeyRt pRt) {
            GetAgentPreferenceAndInterestV2_DetailsRp _rp = new GetAgentPreferenceAndInterestV2_DetailsRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wData = _info.GetAgentPreferenceAndInterestV2_Details(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wData = null;
            }

            return _rp;
        }

        public OnlyMsgRp_Base PostIpad3BO(PostIpad3BORt pRt) {

            OnlyMsgRp_Base _rtn = new OnlyMsgRp_Base();
            int? _ErrCode = 0;
            string _msg = String.Empty;


            try {
                Ipad3BoUtils _ipadUtils = new Ipad3BoUtils();

                switch (pRt.pType) {
                    case IPAD3BOType.Post_Profile:
                        _ipadUtils.Ipad3Bo_PostAgentProfileAction((Ipad3Bo_PostAgentProfileActionModel)pRt.pPostAgentProfileActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.Post_Rolling:
                        _ipadUtils.Ipad3Bo_PostAgentRollingAction((Ipad3Bo_PostAgentRollingActionModel)pRt.pPostAgentRollingActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.Post_CardAction:
                        _ipadUtils.Ipad3Bo_PostAgentCardAction((Ipad3Bo_PostAgentCardActionModel)pRt.pPostAgentCardActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.Post_PasswordAction:
                        _ipadUtils.Ipad3Bo_PostAgentPasswordAction((Ipad3Bo_PostAgentPasswordActionModel)pRt.pPostAgentPasswordActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.SC_Post_Profile:
                        _ipadUtils.SC_Ipad3Bo_PostAgentProfileAction((Ipad3Bo_PostAgentProfileActionModel)pRt.pPostAgentProfileActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.SC_Post_Rolling:
                        _ipadUtils.SC_Ipad3Bo_PostAgentRollingAction((Ipad3Bo_PostAgentRollingActionModel)pRt.pPostAgentRollingActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.SC_Post_CardAction:
                        _ipadUtils.SC_Ipad3Bo_PostAgentCardAction((Ipad3Bo_PostAgentCardActionModel)pRt.pPostAgentCardActionModel, ref _ErrCode, ref _msg);
                        break;
                    case IPAD3BOType.SC_Post_PasswordAction:
                        _ipadUtils.SC_Ipad3Bo_PostAgentPasswordAction((Ipad3Bo_PostAgentPasswordActionModel)pRt.pPostAgentPasswordActionModel, ref _ErrCode, ref _msg);
                        break;
                    default:
                        _msg = "Type Not Support";
                        break;
                }
                if (_ErrCode == 0) {
                    _msg = "OK";
                }
            } catch (Exception _ex) {
                _ErrCode = 999;
                _msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            _rtn.ErrCode = _ErrCode;
            _rtn.msg = _msg;
            return _rtn;
        }

        //public GetAddressListRp GetAddressList(GetAddressListRt pRt) {
        //    GetAddressListRp _rp = new GetAddressListRp();

        //    string _msg = String.Empty;

        //    try {
        //        BaseInfo _info = new BaseInfo();
        //        _rp.wLst = _info.GetAddressList(pRt, ref _msg);
        //        _rp.wRecordCount = _rp.wLst.Count;
        //        _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
        //    } catch (Exception _ex) {
        //        _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
        //        _rp.wLst = null;
        //    }

        //    return _rp;
        //}

        public GetAgentLabelMDRp GetAgentLabel_MD(GetAgentLabelMDRt pRt) {
            GetAgentLabelMDRp _rp = new GetAgentLabelMDRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentLabel_MD(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetNameCardRp GetNameCard(GetNameCardRt pRt) {
            GetNameCardRp _rp = new GetNameCardRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetNameCard(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetNameCardLstRp GetNameCardLst(GetNameCardLstRt pRt) {
            GetNameCardLstRp _rp = new GetNameCardLstRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetNameCardLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetIVRSuccessRp GetIVRSuccess(GetIVRSuccessRt pRt) {
            GetIVRSuccessRp _rp = new GetIVRSuccessRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetIVRSuccess(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetIVRSuccessRp SetIVRSuccess(SetIVRSuccessRt pRt) {
            SetIVRSuccessRp _rp = new SetIVRSuccessRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetIVRSuccess(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public GetSMSLang_ByAgentCodeInRp GetSMSLang_ByAgentCodeIn(GetSMSLang_ByAgentCodeInRt pRt) {
            GetSMSLang_ByAgentCodeInRp _rp = new GetSMSLang_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSMSLang_ByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentAuthTelByAgentCodeInRp GetAgentAuthTelByAgentCodeIn(GetAgentAuthTelByAgentCodeInRt pRt) {
            GetAgentAuthTelByAgentCodeInRp _rp = new GetAgentAuthTelByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentAuthTelByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetNameCardRp SetNameCard(SetNameCardRt pRt) {
            SetNameCardRp _rp = new SetNameCardRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetNameCard(pRt, ref _errCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _errCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.msg = _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCustomerRemarkRp GetCustomerRemark(GetCustomerRemarkRt pRt) {
            GetCustomerRemarkRp _rp = new GetCustomerRemarkRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCustomerRemark(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentIdentityLstRp GetAgentIdentityLst(GetAgentIdentityLstRt pRt) {
            GetAgentIdentityLstRp _rp = new GetAgentIdentityLstRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentIdentityLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSummaryPhotoRp GetAgentSummaryPhoto(GetAgentSummaryPhotoRt pRt) {
            GetAgentSummaryPhotoRp _rp = new GetAgentSummaryPhotoRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentSummaryPhoto(pRt, ref _msg);


                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {

                _rp.wLst = null;
            }

            return _rp;
        }


        public GetCalendarInfoByDateRp GetCalendarInfoByDate(GetCalendarInfoByDateRt pRt) {
            GetCalendarInfoByDateRp _rp = new GetCalendarInfoByDateRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCalendarInfoByDate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCalendarInfoListRp GetCalendarInfoList(GetCalendarInfoListRt pRt) {
            GetCalendarInfoListRp _rp = new GetCalendarInfoListRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCalendarInfoList(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCalendarInfoRp GetCalendarInfo(GetCalendarInfoRt pRt) {
            GetCalendarInfoRp _rp = new GetCalendarInfoRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCalendarInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public OnlyMsgRp_Base SetCalendarInfo(SetCalendarInfoRt pRt) {
            OnlyMsgRp_Base _rp = new OnlyMsgRp_Base();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _info.SetCalendarInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetFunctionSearchPanelRp GetFunctionSearchPanel(GetFunctionSearchPanelRt pRt) {
            GetFunctionSearchPanelRp _rp = new GetFunctionSearchPanelRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetFunctionSearchPanel(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetSMSTemplateByTemplatePrefixRp GetSMSTemplateByTemplatePrefix(GetSMSTemplateByTemplatePrefixRt pRt) {
            GetSMSTemplateByTemplatePrefixRp _rp = new GetSMSTemplateByTemplatePrefixRp();
            string _msg = String.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSMSTemplateByTemplatePrefix(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_BaseRp GetMD_AgentDataAnalysis_Base(GetMD_AgentDataAnalysis_BaseRt pRt) {
            GetMD_AgentDataAnalysis_BaseRp _rp = new GetMD_AgentDataAnalysis_BaseRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_Base(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string GetAgentMobileStatus(string apiName, string pAgentCodeIn) {
            string _response = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _response = _info.GetAgentMobileStatus(apiName, pAgentCodeIn);
            } catch (Exception ex) {
                _response = ex.Message;
            }
            return _response;
        }

        public GetMDAgentList_MDDRp GetMDAgentList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentList_MDDRp _rp = new GetMDAgentList_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDAgentNewAssignList_MDDRp GetMDAgentNewAssignList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentNewAssignList_MDDRp _rp = new GetMDAgentNewAssignList_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentNewAssignList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDAgentTransferList_MDDRp GetMDAgentTransferList_MDD(GetMDAgentSearchRt pRt) {
            GetMDAgentTransferList_MDDRp _rp = new GetMDAgentTransferList_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentTransferList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentTripListByRollInTimeRp GetAgentTripListByRollInTime(GetAgentTripListByRollInTimeRt pRt) {
            GetAgentTripListByRollInTimeRp _rp = new GetAgentTripListByRollInTimeRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentTripListByRollInTime(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDAgentTripList_MonthSchedule_MDDRp GetMDAgentTripList_MonthSchedule_MDD(GetMDAgentTripList_MonthSchedule_MDDRt pRt) {
            GetMDAgentTripList_MonthSchedule_MDDRp _rp = new GetMDAgentTripList_MonthSchedule_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentTripList_MonthSchedule_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }
        public GetMDAgentTripList_Month_MDDRp GetMDAgentTripList_Month_MDD(GetMDAgentTripList_Month_MDDRt pRt) {
            GetMDAgentTripList_Month_MDDRp _rp = new GetMDAgentTripList_Month_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentTripList_Month_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetTeamMemberList_MDDRp GetTeamMemberList_MDD(GetTeamMemberList_MDDRt pRt) {
            GetTeamMemberList_MDDRp _rp = new GetTeamMemberList_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetTeamMemberList_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetMDTeamAnalysisRp GetMDTeamAnalysis(GetMDTeamAnalysisRt pRt) {
            GetMDTeamAnalysisRp _rp = new GetMDTeamAnalysisRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDTeamAnalysis(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }



        public GetMDAgentTripDtlList_Month_MDDRp GetMDAgentTripDtlList_Month_MDD(GetMDAgentTripDtlList_Month_MDDRt pRt) {
            GetMDAgentTripDtlList_Month_MDDRp _rp = new GetMDAgentTripDtlList_Month_MDDRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentTripDtlList_Month_MDD(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetAgentCardRp GetAgentCard(GetAgentCardRt pRt) {
            GetAgentCardRp _rp = new GetAgentCardRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentCard(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentLstByRefRIDRp GetDocumentLstByRefRID(GetDocumentLstByRefRIDRt pRt) {
            GetDocumentLstByRefRIDRp _rp = new GetDocumentLstByRefRIDRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentLstByRefRID(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMDTeamContactRp GetMDTeamContact(GetMDTeamContactRt pRt) {
            GetMDTeamContactRp _rp = new GetMDTeamContactRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDTeamContact(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }



        public GetMDBossPhoto_ByAgentCodeInRp GetMDBossPhoto_ByAgentCodeIn(GetMDBossPhoto_ByAgentCodeInRt pRt) {
            GetMDBossPhoto_ByAgentCodeInRp _rp = new GetMDBossPhoto_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDBossPhoto_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }


        public GetCheckIVRRp GetCheckIVR(GetCheckIVRRt pRt) {
            GetCheckIVRRp _rp = new GetCheckIVRRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCheckIVR(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetDocumentByGuidRp GetDocumentByGuid(GetDocumentByGuidRt pRt) {
            GetDocumentByGuidRp _rp = new GetDocumentByGuidRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByGuid(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetDocumentByGuidRp GetDocumentByGuidSUNERP(GetDocumentByGuidRt pRt) {
            GetDocumentByGuidRp _rp = new GetDocumentByGuidRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByGuidSUNERP(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetMDAgentList_MDD_V2Rp GetMDAgentList_MDD_V2(GetMDAgentSearchRt pRt) {
            GetMDAgentList_MDD_V2Rp _rp = new GetMDAgentList_MDD_V2Rp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMDAgentList_MDD_V2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetFollowTeamMember_ByAgentCodeInRp GetFollowTeamMember_ByAgentCodeIn(GetFollowTeamMember_ByAgentCodeInRt pRt) {
            GetFollowTeamMember_ByAgentCodeInRp _rp = new GetFollowTeamMember_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetFollowTeamMember_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }


        public GetIOUDialRp GetIOUDial(GetByRowIdRt_Base pRt) {
            GetIOUDialRp _rp = new GetIOUDialRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetIOUDial(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public GetIOUDialDtlRp GetIOUDialDtl(GetByRowIdRt_Base pRt) {
            GetIOUDialDtlRp _rp = new GetIOUDialDtlRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetIOUDialDtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.wLst = null;
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }
            return _rp;
        }

        public SetIOUDialRp SetIOUDial(SetIOUDialRt pRt) {
            SetIOUDialRp _rp = new SetIOUDialRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetIOUDial(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public GetMD_AgentDataAnalysis_V2_Manage_MeetingRp GetMD_AgentDataAnalysis_V2_Manage_Meeting(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_MeetingRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_MeetingRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Meeting(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                //_rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetMD_AgentDataAnalysis_V2_Manage_DinnerRp GetMD_AgentDataAnalysis_V2_Manage_Dinner(GetMD_AgentDataAnalysis_V2Rt rt) {
            GetMD_AgentDataAnalysis_V2_Manage_DinnerRp _rp = new GetMD_AgentDataAnalysis_V2_Manage_DinnerRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetMD_AgentDataAnalysis_V2_Manage_Dinner(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                //_rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetAgentPointExp_V2Rp GetAgentPointExp_V2(GetAgentPointExp_V2Rt rt) {
            GetAgentPointExp_V2Rp _rp = new GetAgentPointExp_V2Rp();
            string _msg = string.Empty;
            int? errCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentPointExp_V2(rt, ref errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                //_rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetRollComboRp GetRollCombo(GetRollComboRt pRt) {
            GetRollComboRp _rp = new GetRollComboRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetRollCombo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetUsrSMSTel_ByAgentCodeInRp GetUsrSMSTel_ByAgentCodeIn(GetUsrSMSRt pRt) {
            GetUsrSMSTel_ByAgentCodeInRp _rp = new GetUsrSMSTel_ByAgentCodeInRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetUsrSMSTel_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                // _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetApiGoogleTranslateRp SetApiGoogleTranslate(SetApiGoogleTranslateRt pRt) {
            SetApiGoogleTranslateRp _rp = new SetApiGoogleTranslateRp();
            string _msg = String.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wTargetStr = _info.SetApiGoogleTranslate(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetPreviewPrintOutInfoRp GetPreviewPrintOutInfo(GetPreviewPrintOutInfoRt pRt) {
            GetPreviewPrintOutInfoRp _rp = new GetPreviewPrintOutInfoRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetPreviewPrintOutInfo(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSuggestCompAmountRp GetSuggestCompAmount(GetSuggestCompAmountRt pRt) {
            GetAgentSuggestCompAmountRp _rp = new GetAgentSuggestCompAmountRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                decimal? sCompAmount, sThisMthCompAmount;
                _info.GetSuggestCompAmount(pRt, ref _msg, out sCompAmount, out sThisMthCompAmount);
                _rp.CompAmount = sCompAmount;
                _rp.ThisMthCompAmount = sThisMthCompAmount;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public CallModifyBenefitsRp CallModifyBenefits(CallModifyBenefitsRt pRt) {
            CallModifyBenefitsRp _rp = new CallModifyBenefitsRp();
            int? _errCode = 0;
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _info.CallModifyBenefits(pRt, ref _errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
            }

            return _rp;
        }

        public GetCapitalTran_FreezeSourceRp GetCapitalTran_FreezeSource(GetCapitalTran_FreezeSourceRt pRt) {
            GetCapitalTran_FreezeSourceRp _rp = new GetCapitalTran_FreezeSourceRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetCapitalTran_FreezeSource(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetBPlayTranDtl_BaseRp GetBPlayTranDtl_Base(GetBPlayTranDtl_BaseRt pRt) {
            GetBPlayTranDtl_BaseRp _rp = new GetBPlayTranDtl_BaseRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetBPlayTranDtl_Base(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetUsrSMSTel_CountTelRp GetUsrSMSTel_CountTel(GetUsrSMSTel_CountTelRt pRt) {
            GetUsrSMSTel_CountTelRp _rp = new GetUsrSMSTel_CountTelRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetUsrSMSTel_CountTel(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        #region "SUNERP"
        public GetDocumentByCategoryDocTypeRp GetDocumentByCategoryDocType(GetDocumentByCategoryDocTypeRt pRt) {
            GetDocumentByCategoryDocTypeRp _rp = new GetDocumentByCategoryDocTypeRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByCategoryDocType(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                // _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetDocumentByCategoryTypeRp GetDocumentByCategoryTypeSUNERP(GetDocumentByCategoryTypeRt pRt) {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetDocumentByCategoryTypeSUNERP(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wByteFileLst = new System.Collections.Generic.List<byte[]>();
                byte[] byteArray = null;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetDocumentRp SetDocumentSUNERP(SetDocumentRt pRt) {
            SetDocumentRp _rp = new SetDocumentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SetDocumentSUNERP(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLookUpItemListByTypesRp GetLookUpItemListByTypes(GetLookUpItemListByTypesRt pRt) {
            GetLookUpItemListByTypesRp _rp = new GetLookUpItemListByTypesRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.GetLookUpItemListByTypes(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wResult.Sum(r => r.Value.Count);
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }


        public GetBlackListInfoByMatchKeyV2Rp GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rp = new GetBlackListInfoByMatchKeyV2Rp();
            string _msg = String.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetBlackListInfoByMatchKeyV2(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentRelatedOutstandingRp GetAgentRelatedOutstanding(GetAgentRelatedOutstandingRt pRt) {
            GetAgentRelatedOutstandingRp _rp = new GetAgentRelatedOutstandingRp();
            string _msg = String.Empty;
            int? errCode = 0;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentRelatedOutstanding(pRt, ref errCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetSMSAgentOutstandingRp GetSMSAgentOutstanding(GetSMSAgentOutstandingRt pRt) {
            GetSMSAgentOutstandingRp _rp = new GetSMSAgentOutstandingRp();
            string _msg = String.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSMSAgentOutstanding(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRecentPitTranDataRp GetRecentPitTranData(GetRecentPitTranDataRt pRt) {
            GetRecentPitTranDataRp _rp = new GetRecentPitTranDataRp();
            string _msg = String.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetRecentPitTranData(pRt);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetSMSAgentCreditLabelRp GetSMSAgentCreditLabel(GetByAgentCodeIn_Base pRt) {
            GetSMSAgentCreditLabelRp _rp = new GetSMSAgentCreditLabelRp();
            string pMsg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetSMSAgentCreditLabel(pRt, ref pMsg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(pMsg) ? "OK" : pMsg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public string GetIsSkipAgentRelatedOutstandingAuthRight(long pUserRid, string pViewModelCode) {
            string _response = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _response = _info.GetIsSkipAgentRelatedOutstandingAuthRight(pUserRid, pViewModelCode);
            } catch (Exception ex) {
                _response = ex.Message;
            }
            return _response;
        }
        #endregion  "SUNERP"

        #region "SUNERP Warehouse"
        public SUNCRM_GetAgentCalendarRp SUNCRM_GetAgentCalendar(SUNCRM_GetAgentCalendarRt pRt) {
            SUNCRM_GetAgentCalendarRp _rp = new SUNCRM_GetAgentCalendarRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SUNCRM_GetAgentCalendar(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SUNCRM_GetAgentActivityListRp SUNCRM_GetAgentActivityList(SUNCRM_GetAgentActivityListRt pRt) {
            SUNCRM_GetAgentActivityListRp _rp = new SUNCRM_GetAgentActivityListRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.SUNCRM_GetAgentActivityList(pRt, ref _msg, out var redisKeyExist);
                _rp.RedisKeyExist = redisKeyExist;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst?.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SUNCRM_GetAgentActivityCountRp SUNCRM_GetAgentActivityCount(SUNCRM_GetAgentActivityCountRt pRt) {
            SUNCRM_GetAgentActivityCountRp _rp = new SUNCRM_GetAgentActivityCountRp();
            string _msg = string.Empty;
            try {
                BaseInfo _info = new BaseInfo();
                _rp.wResult = _info.SUNCRM_GetAgentActivityCount(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wResult.Values.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wResult = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetRecentAgentBenefitsListV2Rp GetRecentAgentBenefitsListV2(GetRecentAgentBenefitsListV2Rt pRt) {
            GetRecentAgentBenefitsListV2Rp _rp = new GetRecentAgentBenefitsListV2Rp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetRecentAgentBenefitsListV2(pRt, ref _msg).ToList();
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }



        public GetAgentBenefitsLstRp GetAgentBenefitsLst(GetAgentBenefitsLstRt pRt) {
            GetAgentBenefitsLstRp _rp = new GetAgentBenefitsLstRp();

            string _msg = String.Empty;

            try {
                BaseInfo _info = new BaseInfo();
                _rp.wLst = _info.GetAgentBenefitsLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion  "SUNERP"
    }
}
