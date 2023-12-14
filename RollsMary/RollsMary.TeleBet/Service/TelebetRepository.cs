using RollsMary.Share.Class;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using RollsMary.TeleBet.TelebetService;
using System;
using System.Threading.Tasks;

namespace RollsMary.TeleBet.Service {
    public class TelebetRepository : ITelebetRepository {
        private TelebetServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            TelebetServiceClient _client = new TelebetServiceClient(_certBaseBinding, ConnectionSet.TelebetEndpointAddress);
            Share.Utils.ConfigureCustomBinding<ITelebetService>(_client);
            return _client;
        }

        public async Task<ActionTelebetMovementRp> ActionTelebetMovement(ActionTelebetMovementRt pRt) {
            ActionTelebetMovementRp _rtn = new ActionTelebetMovementRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.ActionTelebetMovementAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public WriteCustTelebetLogRp WriteCustTelebetLog(WriteCustTelebetLogRt pRt) {
            WriteCustTelebetLogRp _rtn = new WriteCustTelebetLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.WriteCustTelebetLog(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public RejectReserveRollingRp RejectReserveRolling(RejectReserveRollingRt pRt) {
            RejectReserveRollingRp _rtn = new RejectReserveRollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.RejectReserveRolling(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerTelebetLog_TelebetRp> GetCustomerTelebetLog_Telebet(GetCustomerTelebetLog_TelebetRt pRt) {
            GetCustomerTelebetLog_TelebetRp _rtn = new GetCustomerTelebetLog_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelebetLog_TelebetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerTelebetTran_TelebetRp> GetCustomerTelebetTran_Telebet(GetCustomerTelebetTran_TelebetRt pRt) {
            GetCustomerTelebetTran_TelebetRp _rtn = new GetCustomerTelebetTran_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelebetTran_TelebetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerTelebetReservation_TelebetRp> GetCustomerTelebetReservation_Telebet(GetCustomerTelebetReservation_TelebetRt pRt) {
            GetCustomerTelebetReservation_TelebetRp _rtn = new GetCustomerTelebetReservation_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelebetReservation_TelebetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerTelbRp> GetCustomerTelb(GetCustomerTelbRt pRt) {
            GetCustomerTelbRp _rtn = new GetCustomerTelbRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelbAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerTelbInfoRp> GetCustomerTelbInfo(GetCustomerTelbInfoRt pRt) {
            GetCustomerTelbInfoRp _rtn = new GetCustomerTelbInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelbInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerTelbV2Rp> GetCustomerTelbV2(GetCustomerTelbV2Rt pRt) {
            GetCustomerTelbV2Rp _rtn = new GetCustomerTelbV2Rp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelbV2Async(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranInfoRp> GetTelebetTranInfo(GetTelebetTranInfoRt pRt) {
            GetTelebetTranInfoRp _rtn = new GetTelebetTranInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranLstRp> GetTelebetTranLst(GetTelebetTranLstRt pRt) {
            GetTelebetTranLstRp _rtn = new GetTelebetTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranDtlRp> GetTelebetTranDtl(GetTelebetTranDtlRt pRt) {
            GetTelebetTranDtlRp _rtn = new GetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranDtl_ByRowIDRp> GetTelebetTranDtl_ByRowID(GetTelebetTranDtl_ByRowIDRt pRt) {
            GetTelebetTranDtl_ByRowIDRp _rtn = new GetTelebetTranDtl_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranDtl_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<SetTelebetPropsChipTranRp> SetTelebetPropsChipTran(SetTelebetPropsChipTranRt pData) {
            SetTelebetPropsChipTranRp _rtn = new SetTelebetPropsChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetPropsChipTranAsync(pData);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<SetTelebetTranDtlRp> SetTelebetTranDtl(GetTelebetTranDtlResult pData, char pActionType) {
            SetTelebetTranDtlRp _rtn = new SetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetTranDtlAsync(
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

        public async Task<SetTelebetTranDtlRp> SetProcessTelebetTranDtl(SetProcessTelebetTranDtlRt pRt, char pActionType) {
            SetTelebetTranDtlRp _rtn = new SetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTelebetTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessTelebetRollingSettleRp> SetProcessTelebetRollingSettle(SetProcessTelebetRollingSettleRt pRt) {
            SetProcessTelebetRollingSettleRp _rtn = new SetProcessTelebetRollingSettleRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTelebetRollingSettleAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPropsChipTranRp> GetPropsChipTran(GetPropsChipTranRt pRt) {
            GetPropsChipTranRp _rtn = new GetPropsChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPropsChipTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetTelebetRollingRequestRp> GetTelebetRollingRequest(GetTelebetRollingRequestRt pRt) {
            GetTelebetRollingRequestRp _rtn = new GetTelebetRollingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetRollingRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<SetProcessTelebetTranRp> SetProcessTelebetTran(GetTelebetTranInfoResult pData, string pIsEasyBetFlow, char pActionType) {
            SetProcessTelebetTranRp _rtn = new SetProcessTelebetTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTelebetTranAsync(
                        new SetProcessTelebetTranRt() {
                            pData = pData,
                            pUpdateUserRid = pData.wUpdBy,
                            bActionType = pActionType,
                            bMainCompNo = LoginInfo.wCompMainNo,
                            bCageCodeIn = LoginInfo.wCageCodeIn,
                            pIsEastBetNewFlow = pIsEasyBetFlow
                        }
                        );
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SCMv2APIRespModel> CallPreFundInComplete(CallPreFundInCompleteRt pRt) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallPreFundInCompleteAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetPropsChipTranRp> SetPropsChipTran(GetPropsChipTranResult pData, char pActionType) {
            SetPropsChipTranRp _rtn = new SetPropsChipTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetPropsChipTranAsync(
                        new SetPropsChipTranRt() {
                            pData = pData,
                            pUpdateBy = pData.wUpdBy,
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

        public async Task<SetTelebetRollingRequestRp> SetTelebetRollingRequest(GetTelebetRollingRequestResult pData, char pActionType) {
            SetTelebetRollingRequestRp _rtn = new SetTelebetRollingRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetRollingRequestAsync(
                        new SetTelebetRollingRequestRt() {
                            pData = pData,
                            pRequestUpdBy = pData.wRequestUpdBy,
                            pUpdateBy = pData.wUpdBy,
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


        public SetCustomerTelebetLogRp SetCustomerTelebetLog(SetCustomerTelebetLogRt pRt) {
            SetCustomerTelebetLogRp _rtn = new SetCustomerTelebetLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetCustomerTelebetLog(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }



        public async Task<GetCustomerTelebetBuyChipLogRp> GetCustomerTelebetBuyChipLog(GetByRowIdRt pRt) {
            GetCustomerTelebetBuyChipLogRp _rtn = new GetCustomerTelebetBuyChipLogRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerTelebetBuyChipLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCustomer_ByRowID_TelebetRp GetCustomer_ByRowID_Telebet(long RowID) {
            GetCustomer_ByRowID_TelebetRp _rtn = new GetCustomer_ByRowID_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomer_ByRowID_Telebet(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetChkDuplicateCustomerRp> GetChkDuplicateCustomer(GetChkDuplicateCustomerRt pRt) {
            GetChkDuplicateCustomerRp _rtn = new GetChkDuplicateCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetChkDuplicateCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCheckAllCustomerRp> GetCheckAllCustomer(GetCheckAllCustomerRt pRt) {
            GetCheckAllCustomerRp _rtn = new GetCheckAllCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCheckAllCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelbCustCreditRp> GetTelbCustCredit(GetTelbCustCreditRt pRt) {
            GetTelbCustCreditRp _rtn = new GetTelbCustCreditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelbCustCreditAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetCustomer(SetCustomerRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCustomerAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetBaseRp> SetCustomerChipTran(SetCustomerChipTranRt pRt) {
            SetBaseRp _rtn = new SetBaseRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetCustomerChipTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetUsrSMSGroupSet_TelbRp> GetUsrSMSGroupSet_TelbAsync(GetUsrSMS_TelbRt pRt) {
            var _rtn = new GetUsrSMSGroupSet_TelbRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSGroupSet_TelbAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetUsrSMSTel_ByUser_TelbRp> GetUsrSMSTel_ByUser_TelbAsync(GetUsrSMS_TelbRt pRt) {
            var _rtn = new GetUsrSMSTel_ByUser_TelbRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetUsrSMSTel_ByUser_TelbAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerChipTranByCustRidRp> GetCustomerChipTranByCustRid(GetCustomerChipTranByCustRidRt pRt) {
            GetCustomerChipTranByCustRidRp _rtn = new GetCustomerChipTranByCustRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerChipTranByCustRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerChipTranByTypeRp> GetCustomerChipTranByType(GetCustomerChipTranByTypeRt pRt) {
            GetCustomerChipTranByTypeRp _rtn = new GetCustomerChipTranByTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerChipTranByTypeAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerChipTranByRowID_TelebetRp> GetCustomerChipTranByRowID_Telebet(long RowID) {
            GetCustomerChipTranByRowID_TelebetRp _rtn = new GetCustomerChipTranByRowID_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerChipTranByRowID_TelebetAsync(new GetByRowIdRt() { RowID = RowID, bMainCompNo = LoginInfo.wCompMainNo });
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerChipTranReturnRp> GetCustomerChipTranReturn(GetCustomerChipTranReturnRt pRt) {
            GetCustomerChipTranReturnRp _rtn = new GetCustomerChipTranReturnRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerChipTranReturnAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public UpdateTelbStatusRp UpdateTelbStatus(UpdateTelbStatusRt pRt) {
            UpdateTelbStatusRp _rtn = new UpdateTelbStatusRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.UpdateTelbStatus(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public UpdateTelebetExtNoRp UpdateTelebetExtNo(UpdateTelebetExtNoRt pRt) {
            UpdateTelebetExtNoRp _rtn = new UpdateTelebetExtNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.UpdateTelebetExtNo(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public LockCustomerTelebetRequestRp LockCustomerTelebetRequest(LockCustomerTelebetRequestRt pRt) {
            LockCustomerTelebetRequestRp _rtn = new LockCustomerTelebetRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.LockCustomerTelebetRequest(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public CallFundInReadyFastStartRp CallFundInReadyFastStart(CallFundInReadyFastStartRt pRt) {
            CallFundInReadyFastStartRp _rtn = new CallFundInReadyFastStartRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CallFundInReadyFastStart(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public CallPreFundInFastStartRp CallPreFundInFastStart(CallPreFundInFastStartRt pRt) {
            CallPreFundInFastStartRp _rtn = new CallPreFundInFastStartRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CallPreFundInFastStart(pRt);

                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCustomerChipTranCurrAmtByCustRid_TelebetRp GetCustomerChipTranCurrAmtByCustRid_Telebet(GetCustomerChipTranCurrAmtByCustRid_TelebetRt pRt) {
            GetCustomerChipTranCurrAmtByCustRid_TelebetRp _rtn = new GetCustomerChipTranCurrAmtByCustRid_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCustomerChipTranCurrAmtByCustRid_Telebet(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public CallPreFundInRequestRp CallPreFundInRequest(CallPreFundInRequestRt pRt) {
            CallPreFundInRequestRp _rtn = new CallPreFundInRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CallPreFundInRequest(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCustomerChipsByCageRp> GetCustomerChipsByCage(GetCustomerChipsByCageRt pRt) {
            GetCustomerChipsByCageRp _rtn = new GetCustomerChipsByCageRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetCustomerChipsByCageAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetCustomerChipMovementCentreRp> SetCustomerChipMovementCentre(SetCustomerChipMovementCentreRt pRt) {
            SetCustomerChipMovementCentreRp _rtn = new SetCustomerChipMovementCentreRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCustomerChipMovementCentreAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranLst_TelebetRp> GetTelebetTranLst_Telebet(GetTelebetTranLst_TelebetRt pRt) {
            GetTelebetTranLst_TelebetRp _rtn = new GetTelebetTranLst_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranLst_TelebetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranDtlLst_TelebetRp> GetTelebetTranDtlLst_Telebet(GetTelebetTranLst_TelebetRt pRt) {
            GetTelebetTranDtlLst_TelebetRp _rtn = new GetTelebetTranDtlLst_TelebetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranDtlLst_TelebetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranDtlLst_ByRowIDRp> GetTelebetTranDtlLst_ByRowIDAsync(GetTelebetTranDtlLst_ByRowIDRt pRt) {
            GetTelebetTranDtlLst_ByRowIDRp _rtn = new GetTelebetTranDtlLst_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranDtlLst_ByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTelebetTranDtlLst_ByRowIDRp GetTelebetTranDtlLst_ByRowID(GetTelebetTranDtlLst_ByRowIDRt pRt) {
            GetTelebetTranDtlLst_ByRowIDRp _rtn = new GetTelebetTranDtlLst_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetTranDtlLst_ByRowID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<SetTelebetExchangeRp> SetTelebetExchangeAsync(SetTelebetExchangeRt pRt) {
            SetTelebetExchangeRp _rtn = new SetTelebetExchangeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetExchangeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SCMv2APIRespModel> CallPreFundInUpdate(long pTelebetTranDtlRowID, decimal pAmount) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallPreFundInUpdateAsync(pTelebetTranDtlRowID, pAmount);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetBPlayCommRp GetBPlayComm(GetBPlayCommRt pRt) {
            GetBPlayCommRp _rtn = new GetBPlayCommRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetBPlayComm(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetBPlayCommRp> GetBPlayCommAsync(GetBPlayCommRt pRt) {
            GetBPlayCommRp _rtn = new GetBPlayCommRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetBPlayCommAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetFundOutRp> SetTelebetFundOutAsync(SetTelebetFundOutRt pRt) {
            SetTelebetFundOutRp _rtn = new SetTelebetFundOutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetFundOutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SCMv2APIRespModel> PreFundOutCompleteAsync(PreFundOutCompleteRt pRt) {
            SCMv2APIRespModel _rtn = new SCMv2APIRespModel();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.PreFundOutCompleteAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEasyBetGameHistBySessionIDRp> GetEasyBetGameHistBySessionIDAsync(GetEasyBetGameHistBySessionIDRt pRt) {
            GetEasyBetGameHistBySessionIDRp _rtn = new GetEasyBetGameHistBySessionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEasyBetGameHistBySessionIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetEasyBetGameRollingHistBySessionIDRp> GetEasyBetGameRollingHistBySessionIDAsync(GetEasyBetGameRollingHistBySessionIDRt pRt) {
            GetEasyBetGameRollingHistBySessionIDRp _rtn = new GetEasyBetGameRollingHistBySessionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetEasyBetGameRollingHistBySessionIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetAgentWalletTranListRp> GetTelebetAgentWalletTranListAsync(GetTelebetAgentWalletTranListRt pRt) {
            GetTelebetAgentWalletTranListRp _rtn = new GetTelebetAgentWalletTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetAgentWalletTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetAgentWalletTranByRowIDRp> GetTelebetAgentWalletTranByRowIDAsync(GetTelebetAgentWalletTranByRowIDRt pRt) {
            GetTelebetAgentWalletTranByRowIDRp _rtn = new GetTelebetAgentWalletTranByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetAgentWalletTranByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessTelebetAgentWalletTranRp> SetProcessTelebetAgentWalletTranAsync(SetProcessTelebetAgentWalletTranRt pRt) {
            SetProcessTelebetAgentWalletTranRp _rtn = new SetProcessTelebetAgentWalletTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTelebetAgentWalletTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetAgentWalletCashoutRp> SetTelebetAgentWalletCashoutAsync(SetTelebetAgentWalletCashoutRt pRt) {
            SetTelebetAgentWalletCashoutRp _rtn = new SetTelebetAgentWalletCashoutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetAgentWalletCashoutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetAgentWalletBalByAgentCodeInRp> GetTelebetAgentWalletBalByAgentCodeInAsync(GetTelebetAgentWalletBalByAgentCodeInRt pRt) {
            GetTelebetAgentWalletBalByAgentCodeInRp _rtn = new GetTelebetAgentWalletBalByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetAgentWalletBalByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTelebetCustomerIDAmountInfoRp> GetTelebetCustomerIDAmountInfoAsync(GetTelebetCustomerIDAmountInfoRt pRt) {
            GetTelebetCustomerIDAmountInfoRp _rtn = new GetTelebetCustomerIDAmountInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetCustomerIDAmountInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTelebetRequestAccountLstRp> GetTelebetRequestAccountLstAsync(GetTelebetRequestAccountLstRt pRt) {
            GetTelebetRequestAccountLstRp _rtn = new GetTelebetRequestAccountLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetRequestAccountLstAsync(pRt);
                } catch (Exception ex) {

                    throw ex;
                }

            }
            return _rtn;
        }

        public async Task<GetTelebetWalletTranListRp> GetTelebetWalletTranListAsync(GetTelebetWalletTranListRt pRt) {
            GetTelebetWalletTranListRp _rtn = new GetTelebetWalletTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetWalletTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetRollingSettleTranRp> GetTelebetRollingSettleTranAsync(GetTelebetRollingSettleTranRt pRt) {
            GetTelebetRollingSettleTranRp _rtn = new GetTelebetRollingSettleTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetRollingSettleTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetWalletTranByRowIDRp> GetTelebetWalletTranByRowIDAsync(GetTelebetWalletTranByRowIDRt pRt) {
            GetTelebetWalletTranByRowIDRp _rtn = new GetTelebetWalletTranByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetWalletTranByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetWalletBalByAgentCodeInRp> GetTelebetWalletBalByAgentCodeInAsync(GetTelebetWalletBalByAgentCodeInRt pRt) {
            GetTelebetWalletBalByAgentCodeInRp _rtn = new GetTelebetWalletBalByAgentCodeInRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetWalletBalByAgentCodeInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessTelebetWalletTranRp> SetProcessTelebetWalletTranAsync(SetProcessTelebetWalletTranRt pRt) {
            SetProcessTelebetWalletTranRp _rtn = new SetProcessTelebetWalletTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTelebetWalletTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetRequestAccountStatusRp> SetTelebetRequestAccountStatusAsync(SetTelebetRequestAccountStatusRt pRt) {
            SetTelebetRequestAccountStatusRp _rtn = new SetTelebetRequestAccountStatusRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetRequestAccountStatusAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetWalletCashoutRp> SetTelebetWalletCashoutAsync(SetTelebetWalletCashoutRt pRt) {
            SetTelebetWalletCashoutRp _rtn = new SetTelebetWalletCashoutRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetWalletCashoutAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetWalletTranAmountInfoRp> GetTelebetWalletTranAmountInfoAsync(GetTelebetWalletTranAmountInfoRt pRt) {
            GetTelebetWalletTranAmountInfoRp _rtn = new GetTelebetWalletTranAmountInfoRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetWalletTranAmountInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByRefRidRp> GetDocumentByRefRidAsync(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rtn = new GetDocumentByRefRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefRidAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranFundInRequestRp> GetTelebetTranFundInRequestAsync(GetTelebetTranFundInRequestRt pRt) {
            GetTelebetTranFundInRequestRp _rtn = new GetTelebetTranFundInRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranFundInRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<CallFundInCompleteRp> CallFundInCompleteAsync(CallFundInCompleteRt pRt) {
            CallFundInCompleteRp _rtn = new CallFundInCompleteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallFundInCompleteAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranFundInRequestByRowIDRp> GetTelebetTranFundInRequestByRowIDAsync(GetTelebetTranFundInRequestByRowIDRt pRt) {
            GetTelebetTranFundInRequestByRowIDRp _rtn = new GetTelebetTranFundInRequestByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranFundInRequestByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<CallFundInRequestRp> CallFundInRequestAsync(CallFundInRequestRt pRt) {
            CallFundInRequestRp _rtn = new CallFundInRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallFundInRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranPlayTypeInfoListRp> GetTelebetTranPlayTypeInfoListAsync(GetTelebetTranPlayTypeInfoListRt pRt) {
            GetTelebetTranPlayTypeInfoListRp _rtn = new GetTelebetTranPlayTypeInfoListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranPlayTypeInfoListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessTelebetTranPlayTypeInfoRp> SetProcessTelebetTranPlayTypeInfoAsync(SetProcessTelebetTranPlayTypeInfoRt pRt) {
            SetProcessTelebetTranPlayTypeInfoRp _rtn = new SetProcessTelebetTranPlayTypeInfoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetProcessTelebetTranPlayTypeInfoAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranListRp> GetTelebetTranListAsync(GetTelebetTranListRt pRt) {
            GetTelebetTranListRp _rtn = new GetTelebetTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTelebetTranDtlLst_ByAdmissionIDRp GetTelebetTranDtlLst_ByAdmissionID(GetTelebetTranDtlLst_ByAdmissionIDRt pRt) {
            GetTelebetTranDtlLst_ByAdmissionIDRp _rtn = new GetTelebetTranDtlLst_ByAdmissionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetTranDtlLst_ByAdmissionID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranList_ByAdmissionIDRp> GetTelebetTranList_ByAdmissionIDAsync(GetTelebetTranList_ByAdmissionIDRt pRt) {
            GetTelebetTranList_ByAdmissionIDRp _rtn = new GetTelebetTranList_ByAdmissionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranList_ByAdmissionIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetProcessTelebetAdjustRollingRp> SetProcessTelebetAdjustRollingAsync(SetProcessTelebetAdjustRollingRt pRt) {
            SetProcessTelebetAdjustRollingRp _rtn = new SetProcessTelebetAdjustRollingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessTelebetAdjustRollingAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SendTelebetSMSRp> SendTelebetSMSAsync(SendTelebetSMSRt pRt) {
            SendTelebetSMSRp _rtn = new SendTelebetSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SendTelebetSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SCMv3_ActionTelebetExchangeRp> SCMv3_ActionTelebetExchangeAsync(SCMv3_ActionTelebetExchangeRt pRt) {
            SCMv3_ActionTelebetExchangeRp _rtn = new SCMv3_ActionTelebetExchangeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SCMv3_ActionTelebetExchangeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<MTB_ActionTelebetExchangeRp> MTB_ActionTelebetExchangeAsync(MTB_ActionTelebetExchangeRt pRt) {
            MTB_ActionTelebetExchangeRp _rtn = new MTB_ActionTelebetExchangeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.MTB_ActionTelebetExchangeAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranDtlTransferAllTranRp> GetTelebetTranDtlTransferAllTranAsync(GetTelebetTranDtlTransferAllTranRt pRt) {
            GetTelebetTranDtlTransferAllTranRp _rtn = new GetTelebetTranDtlTransferAllTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranDtlTransferAllTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetGameHistByAdmissionIDRp> GetTelebetGameHistByAdmissionIDAsync(GetTelebetGameHistByAdmissionIDRt pRt) {
            GetTelebetGameHistByAdmissionIDRp _rtn = new GetTelebetGameHistByAdmissionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetGameHistByAdmissionIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTeleBetGameRollingHistByAdmissionIDRp> GetTeleBetGameRollingHistByAdmissionIDAsync(GetTeleBetGameRollingHistByAdmissionIDRt pRt) {
            GetTeleBetGameRollingHistByAdmissionIDRp _rtn = new GetTeleBetGameRollingHistByAdmissionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTeleBetGameRollingHistByAdmissionIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SCMv3_SetTelebetTranDtlRp> SCMv3_SetTelebetTranDtlAsync(SCMv3_SetTelebetTranDtlRt pRt) {
            SCMv3_SetTelebetTranDtlRp _rtn = new SCMv3_SetTelebetTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SCMv3_SetTelebetTranDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelbCustAvailCreditRp> GetTelbCustAvailCreditAsync(GetTelbCustAvailCreditRt pRt) {
            GetTelbCustAvailCreditRp _rtn = new GetTelbCustAvailCreditRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelbCustAvailCreditAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetTranCheckOutByAdmissionIDRp> GetTelebetTranCheckOutByAdmissionIDAsync(GetTelebetTranCheckOutByAdmissionIDRt pRt) {
            GetTelebetTranCheckOutByAdmissionIDRp _rtn = new GetTelebetTranCheckOutByAdmissionIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetTranCheckOutByAdmissionIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<RetryTeleBetApprovalFundInCompleteRp> RetryTeleBetApprovalFundInCompleteAsync(RetryTeleBetApprovalFundInCompleteRt pRt) {
            RetryTeleBetApprovalFundInCompleteRp _rtn = new RetryTeleBetApprovalFundInCompleteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.RetryTeleBetApprovalFundInCompleteAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SCMv3_ActionExtGrpConfirmRp> SCMv3_ActionExtGrpConfirmAsync(SCMv3_ActionExtGrpConfirmRt pRt) {
            SCMv3_ActionExtGrpConfirmRp _rtn = new SCMv3_ActionExtGrpConfirmRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SCMv3_ActionExtGrpConfirmAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetTranDtlExtRp> SetTelebetTranDtlExtAsync(SetTelebetTranDtlExtRt pRt) {
            SetTelebetTranDtlExtRp _rtn = new SetTelebetTranDtlExtRp();
            using (TelebetServiceClient _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetTranDtlExtAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetMTBActionWalletFundInRp> SetMTBActionWalletFundInAsync(SetMTBActionWalletFundInRt pRt) {
            SetMTBActionWalletFundInRp _rtn = new SetMTBActionWalletFundInRp();
            using (TelebetServiceClient _client = CreateClient()) {
                try {
                    _rtn = await _client.SetMTBActionWalletFundInAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }


        public async Task<GetTelebetAgentRatioAmountLstRp> GetTelebetAgentRatioAmountLstAsync(GetTelebetAgentRatioAmountLstRt pRt) {
            GetTelebetAgentRatioAmountLstRp _rtn = new GetTelebetAgentRatioAmountLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetAgentRatioAmountLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetPropsChipTranListRp> GetTelebetPropsChipTranListAsync(GetTelebetPropsChipTranListRt pRt) {
            GetTelebetPropsChipTranListRp _rtn = new GetTelebetPropsChipTranListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetPropsChipTranListAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<CallPropsChipCompleteRp> CallPropsChipCompleteAsync(CallPropsChipCompleteRt pRt) {
            CallPropsChipCompleteRp _rtn = new CallPropsChipCompleteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallPropsChipCompleteAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<CallRetryTelebetPropsChipApprovalCallOutCompleteRp> CallRetryTelebetPropsChipApprovalCallOutCompleteAsync(CallRetryTelebetPropsChipApprovalCallOutCompleteRt pRt) {
            CallRetryTelebetPropsChipApprovalCallOutCompleteRp _rtn = new CallRetryTelebetPropsChipApprovalCallOutCompleteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CallRetryTelebetPropsChipApprovalCallOutCompleteAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetPropsChipTranListByRowIDRp> GetTelebetPropsChipTranListByRowIDAsync(GetTelebetPropsChipTranListByRowIDRt pRt) {
            GetTelebetPropsChipTranListByRowIDRp _rtn = new GetTelebetPropsChipTranListByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetPropsChipTranListByRowIDAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTelebetPropsChipTranListByRowIDRp GetTelebetPropsChipTranListByRowID(GetTelebetPropsChipTranListByRowIDRt pRt) {
            GetTelebetPropsChipTranListByRowIDRp _rtn = new GetTelebetPropsChipTranListByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetPropsChipTranListByRowID(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetPropsChipTranListRequestRp> GetTelebetPropsChipTranListRequestAsync(GetTelebetPropsChipTranListRequestRt pRt) {
            GetTelebetPropsChipTranListRequestRp _rtn = new GetTelebetPropsChipTranListRequestRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetPropsChipTranListRequestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetTelebetCommSetRp> GetTelebetCommSetAsync(GetTelebetCommSetRt pRt) {
            GetTelebetCommSetRp _rtn = new GetTelebetCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTelebetCommSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<SetTelebetCommSetRp> SetTelebetCommSetAsync(SetTelebetCommSetRt pRt) {
            SetTelebetCommSetRp _rtn = new SetTelebetCommSetRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetTelebetCommSetAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetTelebetCompSetOptLstRp GetTelebetCompSetOptLst(OnlyBaseRt pRt) {
            GetTelebetCompSetOptLstRp _rtn = new GetTelebetCompSetOptLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetCompSetOptLst(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetTelebetCompanySiteListRp GetTelebetCompanySiteList(OnlyBaseRt pRt) {
            GetTelebetCompanySiteListRp _rtn = new GetTelebetCompanySiteListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTelebetCompanySiteList(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetMarkerListForOrderingRp> GetMarkerListForOrderingAsync(GetMarkerListForOrderingRt pRt) {
            GetMarkerListForOrderingRp _rtn = new GetMarkerListForOrderingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetMarkerListForOrderingAsync(pRt);
                }
                catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
    }
}
