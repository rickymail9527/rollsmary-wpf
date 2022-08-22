using System;
using System.Threading.Tasks;
using RollsMary.Marker.MarkerService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;

namespace RollsMary.Marker.Service {
    public class MarkerRepository : IMarkerRepository {

        private MarkerServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            MarkerServiceClient _client = new MarkerServiceClient(_certBaseBinding, ConnectionSet.MarkerEndpointAddress);
            Share.Utils.ConfigureCustomBinding<IMarkerService>(_client);
            return _client;
        }

        public async Task<GetAgentCreditRp> GetAgentCredit(GetAgentCreditRt pRt) {
            GetAgentCreditRp _rtn = new GetAgentCreditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUsrId = LoginInfo.wUserId;
                    pRt.bFromIPadUserId = LoginInfo.wUserId;
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentCreditAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }


        public async Task<GetAgentCredit_ByFilterRp> GetAgentCredit_ByFilter(long? RowID, string agentCodein, string status) {
            GetAgentCredit_ByFilterRp _rtn = new GetAgentCredit_ByFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentCredit_ByFilterAsync(new GetAgentCredit_ByFilterRt() { RowID = RowID, pAgentCodeIn = agentCodein, pStatus = status, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTranRp> GetCapitalTran(GetCapitalTranRt pRt) {
            GetCapitalTranRp _rtn = new GetCapitalTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCapitalTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTran_ByRowIDRp> GetGetCapitalTran_ByRowID(long RowID) {
            GetCapitalTran_ByRowIDRp _rtn = new GetCapitalTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetGetCapitalTran_ByRowIDAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTranWithSameRefNoRp> GetCapitalTranWithSameRefNo(string pRefNo, long pRowId) {
            GetCapitalTranWithSameRefNoRp _rtn = new GetCapitalTranWithSameRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCapitalTranWithSameRefNoAsync(new GetCapitalTranWithSameRefNoRt() { pRefNo = pRefNo, pRowId = pRowId, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditTran_ByKeyRp> GetCreditTran_ByKey(long? RowID, string agentCodein = null) {
            GetCreditTran_ByKeyRp _rtn = new GetCreditTran_ByKeyRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditTran_ByKeyAsync(new GetByKeyRt() { RowID = RowID, pAgentCodeIn = agentCodein, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetCreditTran(GetAgentCreditResult pData, ActionType pActionType) {
            string _rtn = "";
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCreditTranAsync(
                        new SetCreditTranRt() {
                            pData = new GetAgentCreditResult[] { pData },
                            bActionType = pActionType == ActionType.INSERT ? 'I' : 'U',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bUsrId = LoginInfo.wUserId
                        });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<string> SetCapitalTran(GetCapitalTranResult pData, ActionType pActionType) {
            string _rtn = "";
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCapitalTranAsync(
                        new SetCapitalTranRt() {
                            pData = new GetCapitalTranResult[] { pData },
                            bActionType = pActionType == ActionType.INSERT ? 'I' : 'U',
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bUsrId = LoginInfo.wUserId
                        });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CheckBindingBPlayRefNoResultCollectionRp> CheckBindingBPlayRefNo(string pRefNo, string pBindType) {
            var _rtn = new CheckBindingBPlayRefNoResultCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckBindingBPlayRefNoAsync(new CheckBindingRefNoRt() { pRefNo = pRefNo, pBindType = pBindType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CheckBindingForeignTourNoResultCollectionRp> CheckBindingForeignTourNo(string pRefNo, string pBindType) {
            var _rtn = new CheckBindingForeignTourNoResultCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckBindingForeignTourNoAsync(new CheckBindingRefNoRt() { pRefNo = pRefNo, pBindType = pBindType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CheckBindingOperateRefNoResultCollectionRp> CheckBindingOperateRefNo(string pRefNo, string pBindType) {
            var _rtn = new CheckBindingOperateRefNoResultCollectionRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckBindingOperateRefNoAsync(new CheckBindingRefNoRt() { pRefNo = pRefNo, pBindType = pBindType, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<BoolRp> CreditCheckExists(string pAgentCodeIn, string pCurrCode) {
            using (var _client = CreateClient()) {
                try {
                    return await _client.CreditCheckExistsAsync(new CreditCheckExistsRt() { pAgentCodeIn = pAgentCodeIn, pCurrCode = pCurrCode });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        public async Task<GetSpecialIOUTranByCageRp> GetSpecialIOUTranByCage(GetSpecialIOUTranByCageRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    pRt.bUsrId = LoginInfo.wUserId;
                    return await _client.GetSpecialIOUTranByCageAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        //Marker 貸款管理
        #region "Marker 貸款管理"
        public async Task<GetIOUTran_ByCageRp> GetIOUTran_ByCage(GetIOUTran_ByCageRt pRt) {
            GetIOUTran_ByCageRp _rtn = new GetIOUTran_ByCageRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTran_ByCageAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_ReturnRp> GetIOUTran_Return(GetIOUTran_ReturnRt pRt) {
            GetIOUTran_ReturnRp _rtn = new GetIOUTran_ReturnRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTran_ReturnAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_Return_MarkerDtlRp> GetIOUTran_Return_MarkerDtl(GetIOUTran_ReturnRt pRt) {
            GetIOUTran_Return_MarkerDtlRp _rtn = new GetIOUTran_Return_MarkerDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTran_Return_MarkerDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_ByRowIDRp> GetIOUTran_ByRowID(GetIOUTran_ByRowIDRt pRt) {
            GetIOUTran_ByRowIDRp _rtn = new GetIOUTran_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTran_ByRowIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        //comment原因：沒有用到，改為Set_TransferCentre
        //public async Task<SetIOUTranRp> SetIOUTran(SetIOUTranRt pRt) {
        //    SetIOUTranRp _rtn = new SetIOUTranRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            pRt.bMainCompNo = LoginInfo.wCompMainNo;
        //            _rtn = await _client.SetIOUTranAsync(pRt);
        //        }
        //        catch (Exception _ex) {
        //            throw _ex;
        //        }
        //    }
        //    return _rtn;
        //}

        /// <summary>
        /// 取得M息,  MarkerDtlViewModel & 	SpecialMarkerDtlViewModel會用到. 舊代碼：Wcf.QuerySP.cs-> GetIOUPenalty_Grp  + lo.Entities.OrderBy(q => q.wCompNo).ThenBy(q => q.wRefNo).FirstOrDefault()
        /// </summary>
        public async Task<GetIOUPenalty_Grp_FirstRow_MarkerRp> GetIOUPenalty_Grp_FirstRow(GetIOUPenalty_Grp_FirstRow_MarkerRt pRt) {
            GetIOUPenalty_Grp_FirstRow_MarkerRp _rtn = new GetIOUPenalty_Grp_FirstRow_MarkerRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUPenalty_Grp_FirstRowAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GenAccessTokenRp> GenAccessToken(string pParam) {
            GenAccessTokenRp _rtn = new GenAccessTokenRp();
            using (var _client = CreateClient()) {
                try {
                    GenAccessTokenRt _rt = new GenAccessTokenRt() { pParam = pParam, bUsrId = LoginInfo.wUserId, bIp = LoginInfo.wCurrentIp };
                    _rtn = await _client.GenAccessTokenAsync(_rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetExcelExportRp> GetExcelExport(string pToken) {
            GetExcelExportRp _rtn = new GetExcelExportRp();
            try {
                using (var _client = CreateClient()) {
                    GetExcelExportRt _rt = new GetExcelExportRt();
                    _rt.wReportToken = pToken;
                    _rtn = await _client.ExcelExportAsync(_rt);
                }
            } catch (Exception ex) {
                throw ex;
            }
            return _rtn;
        }

        public async Task<GetAgentAuthByCodeInRp> GetAgentAuthByCodeIn(GetAgentAuthByCodeInRt pRt) {
            GetAgentAuthByCodeInRp _rtn = new GetAgentAuthByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentAuthByCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUBonusStatusRp> GetIOUBonusStatus(GetIOUBonusStatusRt pRt) {
            GetIOUBonusStatusRp _rtn = new GetIOUBonusStatusRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUBonusStatusAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUCreditSummaryRp> GetIOUCreditSummary(GetIOUCreditSummaryRt pRt) {
            GetIOUCreditSummaryRp _rtn = new GetIOUCreditSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUCreditSummaryAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUCreditSummaryV2Rp> GetIOUCreditSummaryV2Async(GetIOUCreditSummaryV2Rt pRt) {
            GetIOUCreditSummaryV2Rp _rtn = new GetIOUCreditSummaryV2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUCreditSummaryV2Async(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetIOUCreditSummaryV2Rp GetIOUCreditSummaryV2(GetIOUCreditSummaryV2Rt pRt) {
            GetIOUCreditSummaryV2Rp _rtn = new GetIOUCreditSummaryV2Rp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetIOUCreditSummaryV2(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp> GetCapitalTranFreezeDtl_Amount_ByRefNoIOUType(GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRt pRt) {
            GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp _rtn = new GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCapitalTranFreezeDtl_Amount_ByRefNoIOUTypeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentIOUContractNoListRp> GetAgentIOUContractNoList(GetAgentIOUContractNoListRt pRt) {
            GetAgentIOUContractNoListRp _rtn = new GetAgentIOUContractNoListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentIOUContractNoListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentSummary_UpLvInfoRp> GetAgentSummary_UpLvInfo(GetAgentSummary_UpLvInfoRt pRt) {
            GetAgentSummary_UpLvInfoRp _rtn = new GetAgentSummary_UpLvInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentSummary_UpLvInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_Count_WithSameRefNoRp> GetIOUTran_Count_WithSameRefNo(GetIOUTran_Count_WithSameRefNoRt pRt) {
            GetIOUTran_Count_WithSameRefNoRp _rtn = new GetIOUTran_Count_WithSameRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTran_Count_WithSameRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustWinLossTranOnBoardRp> GetCustWinLossTranOnBoard(GetCustWinLossTranOnBoardRt pRt) {
            GetCustWinLossTranOnBoardRp _rtn = new GetCustWinLossTranOnBoardRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCustWinLossTranOnBoardAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentChipSummary_AmountByCurrCodeRp> GetAgentChipSummary_AmountByCurrCode(GetAgentChipSummary_AmountByCurrCodeRt pRt) {
            GetAgentChipSummary_AmountByCurrCodeRp _rtn = new GetAgentChipSummary_AmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetAgentChipSummary_AmountByCurrCodeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt) {
            GetAgentSummary_BAmountByCurrCodeRp _rtn = new GetAgentSummary_BAmountByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_BAmountByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetAgentSummary_HoldChipAmtByCurrCodeRp GetAgentSummary_HoldChipAmtByCurrCode(GetAgentSummary_HoldChipAmtByCurrCodeRt pRt) {
            GetAgentSummary_HoldChipAmtByCurrCodeRp _rtn = new GetAgentSummary_HoldChipAmtByCurrCodeRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetAgentSummary_HoldChipAmtByCurrCode(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rtn = new GetChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bUserLineGrp = LoginInfo.wLineGrp;
                    _rtn = _client.GetChipTran(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentSelfTotalAmtByAgentCodeInRp GetAgentSelfTotalAmtByAgentCodeIn(GetAgentSelfTotalAmtByAgentCodeInRt pRt) {
            GetAgentSelfTotalAmtByAgentCodeInRp _rtn = new GetAgentSelfTotalAmtByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentSelfTotalAmtByAgentCodeIn(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        #endregion "Marker 貸款管理"

        public async Task<GetSpecialIOUTranReturnRp> GetSpecialIOUTranReturn(GetSpecialIOUTranReturnRt pRt) {
            GetSpecialIOUTranReturnRp _rtn = new GetSpecialIOUTranReturnRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUTranReturnAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUTranByCage_ReturnRp> GetSpecialIOUTranByCage_Return(GetSpecialIOUTranByCage_ReturnRt pRt) {
            GetSpecialIOUTranByCage_ReturnRp _rtn = new GetSpecialIOUTranByCage_ReturnRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUTranByCage_ReturnAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUTran_SameRefNoRp> GetSpecialIOUTran_SameRefNo(GetSpecialIOUTran_SameRefNoRt pRt) {
            GetSpecialIOUTran_SameRefNoRp _rtn = new GetSpecialIOUTran_SameRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUTran_SameRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_BySIOURefNoRp> GetIOUTran_BySIOURefNo(GetIOUTran_BySIOURefNoRt pRt) {
            GetIOUTran_BySIOURefNoRp _rtn = new GetIOUTran_BySIOURefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_BySIOURefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUTran_ByRowIdRp> GetSpecialIOUTran_ByRowId(GetSpecialIOUTran_ByRowIdRt pRt) {
            GetSpecialIOUTran_ByRowIdRp _rtn = new GetSpecialIOUTran_ByRowIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUTran_ByRowIdAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSPOrIOUTranForRelationRp> GetSPOrIOUTranForRelation(GetSPOrIOUTranForRelationRt pRt) {
            GetSPOrIOUTranForRelationRp _rtn = new GetSPOrIOUTranForRelationRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSPOrIOUTranForRelationAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CheckForeignTourNoRp> CheckForeignTourNo(CheckForeignTourNoRt pRt) {
            CheckForeignTourNoRp _rtn = new CheckForeignTourNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckForeignTourNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        #region "sms"
        //public async Task<GetSMSLvl1TemplateRp> GetSMSLvl1Template(string pTemplateType, int pRecipientType, string pLangType, int pPageSize, int pPageNum) {
        //    GetSMSLvl1TemplateRp _rtn = new GetSMSLvl1TemplateRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            GetSMSTemplateRt _rt = new GetSMSTemplateRt() {
        //                pTemplateType = pTemplateType,
        //                pRecipientType = pRecipientType,
        //                pLangType = pLangType,
        //                bPageSize = pPageSize,
        //                bPageNum = pPageNum
        //            };
        //            _rtn = await _client.GetSMSLvl1TemplateAsync(_rt);

        //            if (_rtn != null && _rtn.wLst != null && _rtn.wLst.Length == 0) {
        //                _rt = new GetSMSTemplateRt() {
        //                    pTemplateType = pTemplateType,
        //                    pRecipientType = 1,
        //                    pLangType = pLangType,
        //                    bPageSize = pPageSize,
        //                    bPageNum = pPageNum
        //                };
        //                _rtn = await _client.GetSMSLvl1TemplateAsync(_rt);
        //            }
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetSMSLvl2TemplateRp> GetSMSLvl2Template(string pTemplateType, int pRecipientType, string pLangType, int pPageSize, int pPageNum) {
        //    GetSMSLvl2TemplateRp _rtn = new GetSMSLvl2TemplateRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            GetSMSTemplateRt _rt = new GetSMSTemplateRt() {
        //                pTemplateType = pTemplateType,
        //                pRecipientType = pRecipientType,
        //                pLangType = pLangType,
        //                bPageSize = pPageSize,
        //                bPageNum = pPageNum
        //            };
        //            _rtn = await _client.GetSMSLvl2TemplateAsync(_rt);

        //            if (_rtn != null && _rtn.wLst != null && _rtn.wLst.Length == 0) {
        //                _rt = new GetSMSTemplateRt() {
        //                    pTemplateType = pTemplateType,
        //                    pRecipientType = 1,
        //                    pLangType = pLangType,
        //                    bPageSize = pPageSize,
        //                    bPageNum = pPageNum
        //                };
        //                _rtn = await _client.GetSMSLvl2TemplateAsync(_rt);
        //            }
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetSMSLvl3TemplateRp> GetSMSLvl3Template(string pTemplateType, int pRecipientType, string pLangType, int pPageSize, int pPageNum) {
        //    GetSMSLvl3TemplateRp _rtn = new GetSMSLvl3TemplateRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            GetSMSTemplateRt _rt = new GetSMSTemplateRt() {
        //                pTemplateType = pTemplateType,
        //                pRecipientType = pRecipientType,
        //                pLangType = pLangType,
        //                bPageSize = pPageSize,
        //                bPageNum = pPageNum
        //            };
        //            _rtn = await _client.GetSMSLvl3TemplateAsync(_rt);

        //            if (_rtn != null && _rtn.wLst != null && _rtn.wLst.Length == 0) {
        //                _rt = new GetSMSTemplateRt() {
        //                    pTemplateType = pTemplateType,
        //                    pRecipientType = 1,
        //                    pLangType = pLangType,
        //                    bPageSize = pPageSize,
        //                    bPageNum = pPageNum
        //                };
        //                _rtn = await _client.GetSMSLvl3TemplateAsync(_rt);
        //            }
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetDataTableRp> GetLastRowDataWithName(string pName) {
        //    GetDataTableRp _rtn = new GetDataTableRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            GetLastRowDataWithNameRt _rt = new GetLastRowDataWithNameRt() {
        //                pName = pName
        //            };
        //            _rtn = await _client.GetLastRowDataWithNameAsync(_rt);
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}

        //public async Task<GetDataTableRp> GetDataWithStoredProcedure(string pStoreProcedureName, long pRowID) {
        //    GetDataTableRp _rtn = new GetDataTableRp();
        //    using (var _client = CreateClient()) {
        //        try {
        //            GetDataWithStoredProcedureRt _rt = new GetDataWithStoredProcedureRt() {
        //                pName = pStoreProcedureName,
        //                pRowID = pRowID
        //            };
        //            _rtn = await _client.GetDataWithStoredProcedureAsync(_rt);
        //        }
        //        catch (Exception ex) {
        //            throw ex;
        //        }
        //    }
        //    return _rtn;
        //}
        #endregion "sms"

        #region //Marker 月結貸款配置管理
        public async Task<GetIOUBonusWorkListRp> GetIOUBonusWorkList(GetIOUBonusWorkListRt pRt) {
            GetIOUBonusWorkListRp _rtn = new GetIOUBonusWorkListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUBonusWorkListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<SetIOUBonusWorkListRp> SetIOUBonusWorkList(SetIOUBonusWorkListRt pRt) {
            SetIOUBonusWorkListRp _rtn = new SetIOUBonusWorkListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetIOUBonusWorkListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetIOUBonusWorkListDtlRp> GetIOUBonusWorkListDtl(GetIOUBonusWorkListDtlRt pRt) {
            GetIOUBonusWorkListDtlRp _rtn = new GetIOUBonusWorkListDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUBonusWorkListDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        #endregion

        public async Task<GetVwIOUTran_ByRowIDOutStandingRp> GetVwIOUTran_ByRowIDOutStanding(GetVwIOUTran_ByRowIDOutStandingRt pRt) {
            GetVwIOUTran_ByRowIDOutStandingRp _rtn = new GetVwIOUTran_ByRowIDOutStandingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetVwIOUTran_ByRowIDOutStandingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_RptAustRp> GetIOUTran_RptAust(GetIOUTran_RptAustRt pRt) {
            GetIOUTran_RptAustRp _rtn = new GetIOUTran_RptAustRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_RptAustAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAgentByCodeInRp> GetAgentByCodeIn(GetAgentByCodeInRt pRt) {
            GetAgentByCodeInRp _rtn = new GetAgentByCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentByCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUPenaltyGenInfoRp> GetIOUPenaltyGenInfo(GetIOUPenaltyGenInfoRt pRt) {
            GetIOUPenaltyGenInfoRp _rtn = new GetIOUPenaltyGenInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUPenaltyGenInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetRptIOUPenalty_DtlRp> GetRptIOUPenalty_Dtl(GetRptIOUPenalty_DtlRt pRt) {
            GetRptIOUPenalty_DtlRp _rtn = new GetRptIOUPenalty_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetRptIOUPenalty_DtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpecialIOUPenalty_DtlRp> GetSpecialIOUPenalty_Dtl(GetSpecialIOUPenalty_DtlRt pRt) {
            GetSpecialIOUPenalty_DtlRp _rtn = new GetSpecialIOUPenalty_DtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpecialIOUPenalty_DtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rtn = new GetAgentCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCapital(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public GetAgentCredit_AgentSummaryRp GetAgentCredit_AgentSummary(GetAgentCapitalRt pRt) {
            GetAgentCredit_AgentSummaryRp _rtn = new GetAgentCredit_AgentSummaryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentCredit_AgentSummary(pRt);
                } catch (Exception) {
                    throw;
                }
            }
            return _rtn;
        }

        public async Task<GetPrintData_IOUTranRp> GetPrintData_IOUTran(GetPrintData_IOUTranRt pRt) {
            GetPrintData_IOUTranRp _rtn = new GetPrintData_IOUTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPrintData_IOUTranAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_BySearchRp> GetIOUTran_BySearch(GetIOUTran_BySearchRt pRt) {
            GetIOUTran_BySearchRp _rtn = new GetIOUTran_BySearchRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_BySearchAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetSpIOUTran_BySearchRp> GetSpIOUTran_BySearch(GetIOUTran_BySearchRt pRt) {
            GetSpIOUTran_BySearchRp _rtn = new GetSpIOUTran_BySearchRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSpIOUTran_BySearchAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCheckAgentCreditExpiryDateRp> GetCheckAgentCreditExpiryDateAsync(GetCheckAgentCreditExpiryDateRt pRt) {
            GetCheckAgentCreditExpiryDateRp _rtn = new GetCheckAgentCreditExpiryDateRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckAgentCreditExpiryDateAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetIOUContractNoRp GetIOUContractNo(GetIOUContractNoRt pRt) {
            GetIOUContractNoRp _rtn = new GetIOUContractNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetIOUContractNo(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTran_ByGuidRp> GetIOUTran_ByGuidAsync(GetIOUTran_ByGuidRt pRt) {
            GetIOUTran_ByGuidRp _rtn = new GetIOUTran_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTran_ByGuidAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTranSource_ByGuidRp> GetIOUTranSource_ByGuidAsync(GetIOUTran_ByGuidRt pRt) {
            GetIOUTranSource_ByGuidRp _rtn = new GetIOUTranSource_ByGuidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIOUTranSource_ByGuidAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditTranPresetByAgentCodeInRp> GetCreditTranPresetByAgentCodeIn(GetCreditTranPresetByAgentCodeInRt pRt) {
            GetCreditTranPresetByAgentCodeInRp _rtn = new GetCreditTranPresetByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditTranPresetByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditApplicationListRp> GetCreditApplicationListAsync(GetCreditApplicationListRt pRt) {
            GetCreditApplicationListRp _rtn = new GetCreditApplicationListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditApplicationListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCreditTranPresetByRowIDRp> GetCreditTranPresetByRowID(GetByRowIdRt pRt) {
            GetCreditTranPresetByRowIDRp _rtn = new GetCreditTranPresetByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCreditTranPresetByRowIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCreditTranPresetRp> SetCreditTranPreset(SetCreditTranPresetRt pRt) {
            SetCreditTranPresetRp _rtn = new SetCreditTranPresetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCreditTranPresetAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCreditTranPresetAmtDateExtendRp> SetCreditTranPresetAmtDateExtend(SetCreditTranPresetAmtDateExtendRt pRt) {
            SetCreditTranPresetAmtDateExtendRp _rtn = new SetCreditTranPresetAmtDateExtendRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCreditTranPresetAmtDateExtendAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetTelebetTranDtlRp GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rtn = new GetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetTranDtl(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetTelebetTranDtlRp SetTelebetTranDtl(GetTelebetTranDtlResult pData, char pActionType) {
            SetTelebetTranDtlRp _rtn = new SetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetTelebetTranDtl(
                        new SetTelebetTranDtlRt() {
                            pData = pData,
                            //pUpdateBy = pData.wUpdBy,
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn

                        }
                        );
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetIOUTranRoveRefNoRp> SetIOUTranRoveRefNo(SetIOUTranRoveRefNoRt pRt) {
            SetIOUTranRoveRefNoRp _rtn = new SetIOUTranRoveRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetIOUTranRoveRefNoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetIOUTranForRoveRefNoRp> GetIOUTranForRoveRefNo(GetIOUTranForRoveRefNoRt pRt) {
            GetIOUTranForRoveRefNoRp _rtn = new GetIOUTranForRoveRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIOUTranForRoveRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public GetTelebetAgentWalletTranByRowIDRp GetTelebetAgentWalletTranByRowID(GetTelebetAgentWalletTranByRowIDRt pRt) {
            GetTelebetAgentWalletTranByRowIDRp _rtn = new GetTelebetAgentWalletTranByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetTelebetAgentWalletTranByRowID(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetProcessTelebetAgentWalletTranRp SetProcessTelebetAgentWalletTran(SetProcessTelebetAgentWalletTranRt pRt) {
            SetProcessTelebetAgentWalletTranRp _rtn = new SetProcessTelebetAgentWalletTranRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetProcessTelebetAgentWalletTran(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<CheckAgentIsCanCancelCreditRp> CheckAgentIsCanCancelCredit(CheckAgentIsCanCancelCreditRt pRt) {
            CheckAgentIsCanCancelCreditRp _rtn = new CheckAgentIsCanCancelCreditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CheckAgentIsCanCancelCreditAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<GetIVRActionVerifyRequestDtlByRidRp> GetIVRActionVerifyRequestDtlByRid(GetIVRActionVerifyRequestDtlByRidRt pRt) {
            GetIVRActionVerifyRequestDtlByRidRp _rtn = new GetIVRActionVerifyRequestDtlByRidRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetIVRActionVerifyRequestDtlByRidAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        public async Task<SetIVRActionVerifyRequestDtlRp> SetIVRActionVerifyRequestDtl(SetIVRActionVerifyRequestDtlRt pRt) {
            SetIVRActionVerifyRequestDtlRp _rtn = new SetIVRActionVerifyRequestDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetIVRActionVerifyRequestDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayTranDtl_MarkerRp> GetBPlayTranDtl_MarkerAsync(GetBPlayTranDtl_MarkerRt pRt) {
            GetBPlayTranDtl_MarkerRp _rtn = new GetBPlayTranDtl_MarkerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayTranDtl_MarkerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetBlackListInfoByMatchKeyV2Rp> GetBlackListInfoByMatchKeyV2(GetBlackListInfoByMatchKeyV2Rt pRt) {
            GetBlackListInfoByMatchKeyV2Rp _rtn = new GetBlackListInfoByMatchKeyV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBlackListInfoByMatchKeyV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        #region "SUNERP"
        public GetTelebetWalletTranByRowIDRp GetTelebetWalletTranByRowID(GetTelebetWalletTranByRowIDRt pRt) {
            GetTelebetWalletTranByRowIDRp _rtn = new GetTelebetWalletTranByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetWalletTranByRowID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetProcessTelebetWalletTranRp SetProcessTelebetWalletTran(SetProcessTelebetWalletTranRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.SetProcessTelebetWalletTran(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
        }

        public async Task<GetAgentOverdueMarkerSummaryByAgentCodeInRp> GetAgentOverdueMarkerSummaryByAgentCodeIn(GetAgentOverdueMarkerSummaryByAgentCodeInRt pRt) {
            GetAgentOverdueMarkerSummaryByAgentCodeInRp _rtn = new GetAgentOverdueMarkerSummaryByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAgentOverdueMarkerSummaryByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetInstantRebateApplication_ByAgentCodeInRp> GetInstantRebateApplication_ByAgentCodeInAsync(GetInstantRebateApplication_ByAgentCodeInRt pRt) {
            GetInstantRebateApplication_ByAgentCodeInRp _rtn = new GetInstantRebateApplication_ByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetInstantRebateApplication_ByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
    }
}
