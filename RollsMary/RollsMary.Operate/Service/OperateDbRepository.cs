using RollsMary.Operate.OperateDbService;
using RollsMary.Share.Class;
using RollsMary.Share.Global;
using System;
using System.Data.Linq;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Operate.Service {
    public class OperateDbRepository : IOperateDbRepository {
        private OperateDbServiceClient CreateClient() {
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            OperateDbServiceClient _client = new OperateDbServiceClient(_certBaseBinding, ConnectionSet.OperateDb_EndpointAddress);
            Share.Utils.ConfigureCustomBinding<IOperateDbService>(_client);
            return _client;
        }

        public async Task<GetEnquiryTranLogRp> GetEnquiryTranLog(GetEnquiryTranLogRt pRt) {
            GetEnquiryTranLogRp _rtn = new GetEnquiryTranLogRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetEnquiryTranLogAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateCompLstRp> GetOperateCompLst(GetOperateCompLstRt pRt) {
            GetOperateCompLstRp _rtn = new GetOperateCompLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateCompLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateCompCreditRp> GetOperateCompCredit(GetOperateCompCreditRt pRt) {
            var _rtn = new GetOperateCompCreditRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateCompCreditAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetOperateCompCredit(SetOperateCompCreditRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetOperateCompCreditAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateCompDtlRp> GetOperateCompDtl(GetOperateCompDtlRt pRt) {
            GetOperateCompDtlRp _rtn = new GetOperateCompDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateCompDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateCompDtlRp> GetOperateCompDtlByAgentCodeIn(GetOperateCompDtlRt pRt) {
            var _rtn = new GetOperateCompDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateCompDtlByAgentCodeInAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetOperateCompRp> SetOperateComp(SetOperateCompRt pRt) {
            SetOperateCompRp _rtn = new SetOperateCompRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetOperateCompAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetOperateCompDtl(SetOperateCompDtlRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetOperateCompDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranCompLstRp> GetOperateTranCompLst(GetOperateTranCompLstRt pRt) {
            var _rtn = new GetOperateTranCompLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranCompLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranDtlRp> GetOperateTranDtl(GetOperateTranDtlRt pRt) {
            var _rtn = new GetOperateTranDtlRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranLstRp> GetOperateTranLst(GetOperateTranLstRt pRt) {
            var _rtn = new GetOperateTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranCountRp> GetOperateTranCount(GetOperateTranCountRt pRt) {
            var _rtn = new GetOperateTranCountRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranCountAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranIOULstRp> GetOperateTranIOULst(GetOperateTranIOULstRt pRt) {
            var _rtn = new GetOperateTranIOULstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranIOULstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranDtlPhotoLstRp> GetOperateTranDtlPhotoLst(GetOperateTranDtlPhotoLstRt pRt) {
            var _rtn = new GetOperateTranDtlPhotoLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranDtlPhotoLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranCustHisLstRp> GetOperateTranCustHisLst(GetOperateTranCustHisLstRt pRt) {
            var _rtn = new GetOperateTranCustHisLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranCustHisLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranSettleDtlByOperateTranRIDRp> GetOperateTranSettleDtlByOperateTranRID(GetOperateTranSettleDtlByOperateTranRIDRt pRt) {
            var _rtn = new GetOperateTranSettleDtlByOperateTranRIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranSettleDtlByOperateTranRIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public GetLookUpByTypeLstRp GetLookUpByTypeLst(GetLookUpByTypeLstRt pRt) {
            var _rtn = new GetLookUpByTypeLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.GetLookUpByTypeLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<CheckOperateStatusBeforeSettleRp> CheckOperateStatusBeforeSettle(CheckOperateStatusBeforeSettleRt pRt) {
            var _rtn = new CheckOperateStatusBeforeSettleRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.CheckOperateStatusBeforeSettleAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<EOperateSettleProcessRp> EOperateSettleProcess(EOperateSettleProcessRt pRt) {
            var _rtn = new EOperateSettleProcessRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.EOperateSettleProcessAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranByRefNoRp> GetOperateTranByRefNo(GetOperateTranByRefNoRt pRt) {
            var _rtn = new GetOperateTranByRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetOperateTranByRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSOperateCustStatusRp> GetSMSOperateCustStatus(GetSMSOperateCustStatusRt pRt) {
            GetSMSOperateCustStatusRp _rtn = new GetSMSOperateCustStatusRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSMSOperateCustStatusAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSOperateShareTelRp> GetSMSOperateShareTelLst(GetSMSOperateShareTelLstRt pRt) {
            GetSMSOperateShareTelRp _rtn = new GetSMSOperateShareTelRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetSMSOperateShareTelLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<ActionOperateRp> ActionOperate(ActionOperateRt pRt) {
            var _rtn = new ActionOperateRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.ActionOperateAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSRp> GetSMS(GetSMSRt pRt) {
            GetSMSRp _rtn = new GetSMSRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSDtlRp> GetSMSDtl(GetSMSDtlRt pRt) {
            GetSMSDtlRp _rtn = new GetSMSDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSMessageLangRp> GetSMSMessageLang(GetSMSMessageLangRt pRt) {
            GetSMSMessageLangRp _rtn = new GetSMSMessageLangRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetSMSMessageLangAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetSMSDtlByIdRp> SetSMSDtl(SetSMSDtlRt pRt) {
            GetSMSDtlByIdRp _rtn = new GetSMSDtlByIdRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetSMSDtlAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<string> WriteUserEnquiryLog(WriteUserEnquiryLogRt pRt) {
            string _rtn = string.Empty; ;
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.WriteUserEnquiryLogAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateSMSRp> GetOperateSMS(GetOperateSMSRt pRt) {
            GetOperateSMSRp _rtn = new GetOperateSMSRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompNo;
                    _rtn = await _client.GetOperateSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetOperateTranSMS(SetOperateTranSMSRt pRt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    pRt.bActionType = 'U';
                    _rp = await _client.SetOperateTranSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> GenOperateDailySMS(GenOperateDailySMSRt pRt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GenOperateDailySMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> SetProcessSMS(Share.Models.SMS.SetProcessSMSModel pRt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetProcessSMSAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetRollTranDtlByOperateTranDtlRIDRp> OP_GetRollTranDtlByOperateTranDtlRID(GetRollTranDtlByOperateTranDtlRIDRt pRt) {
            GetRollTranDtlByOperateTranDtlRIDRp _rtn = new GetRollTranDtlByOperateTranDtlRIDRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompNo;
                    _rtn = await _client.OP_GetRollTranDtlByOperateTranDtlRIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public GetOperateGameSiteLstRp OP_GetOperateGameSiteLst() {
            var _rtn = new GetOperateGameSiteLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.OP_GetOperateGameSiteLst();
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }
        public GetOperateGameSiteLstRp OP_GetOperateGameSiteLstNotAsync() {
            var _rtn = new GetOperateGameSiteLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.OP_GetOperateGameSiteLst();
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }
        public async Task<GetOperateGameSiteLstRp> OP_GetOperateAvailableGameSiteLst(GetOperateAvailableGameSiteLstRt pRt) {
            var _rtn = new GetOperateGameSiteLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.OP_GetOperateAvailableGameSiteLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public CheckOperateSettleCutOffRp CheckOperateSettleCutOff(CheckOperateSettleCutOffRt pRt) {
            CheckOperateSettleCutOffRp _rtn = new CheckOperateSettleCutOffRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompNo;
                    _rtn = _client.CheckOperateSettleCutOff(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> OP_SetChangeAppsPassword(SetChangeAppsPasswordRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.OP_SetChangeAppsPasswordAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetProcessOperatingApprovalRp> SetProcessOperatingApproval(SetProcessOperatingApprovalRt pRt) {
            SetProcessOperatingApprovalRp _rp = new SetProcessOperatingApprovalRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompNo;
                    _rp = await _client.SetProcessOperatingApprovalAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTranDtl_PLACERp> GetOperateTranDtl_PLACE(GetOperateTranDtl_PLACERt pRt) {
            GetOperateTranDtl_PLACERp _rp = new GetOperateTranDtl_PLACERp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranDtl_PLACEAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }

            return _rp;
        }

        public async Task<SetOperateTranDtlPhotoRp> SetOperateTranDtlPhoto(SetOperateTranDtlPhotoRt pRt) {
            var _rtn = new SetOperateTranDtlPhotoRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetOperateTranDtlPhotoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranStaffRp> GetOperateTranStaff(GetOperateTranStaffRt pRt) {
            var _rtn = new GetOperateTranStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOperateTranStaffAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public GetOperateTranStaffRp GetOperateTranStaffForOperateTran(GetOperateTranStaffRt pRt) {
            var _rtn = new GetOperateTranStaffRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetOperateTranStaff(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetOperateTranStaffRp> SetOperateTranStaff(SetOperateTranStaffRt pRt) {
            var _rtn = new SetOperateTranStaffRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.SetOperateTranStaffAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OP_GetAllShiftUserRp> OP_GetAllShiftUser(OP_GetAllShiftUserRt pRt) {
            var _rtn = new OP_GetAllShiftUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.OP_GetAllShiftUserAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OP_GetShiftUser_OperateFollowRp> OP_GetShiftUser_OperateFollow(OP_GetShiftUser_OperateFollowRt pRt) {
            var _rtn = new OP_GetShiftUser_OperateFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.OP_GetShiftUser_OperateFollowAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetDetectFaceRp> GetDetectFace(GetDetectFaceRt pRt) {
            var _rtn = new GetDetectFaceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDetectFaceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetIdentifyFaceRp> GetIdentifyFace(GetIdentifyFaceRt pRt) {
            var _rtn = new GetIdentifyFaceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetIdentifyFaceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetOperateTranFace(SetOperateTranFaceRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOperateTranFaceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public OnlyMsgRp DeleteFacePhoto(DeleteFacePhotoRt pRt) {
            OnlyMsgRp _rp = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.DeleteFacePhoto(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTranDtl_ByCustomerRIDRp> GetOperateTranDtl_ByCustomerRID(GetOperateTranDtl_ByCustomerRIDRt pRt) {
            var _rtn = new GetOperateTranDtl_ByCustomerRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOperateTranDtl_ByCustomerRIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetOperateTranSectionRp> SetOperateTranSection(SetOperateTranSectionRt pRt) {
            SetOperateTranSectionRp _rp = new SetOperateTranSectionRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompNo;
                    _rp = await _client.SetOperateTranSectionAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTranSeqSectionSiteRp> GetOperateTranSeqSectionSite(GetOperateTranSeqSectionSiteRt pRt) {
            var _rtn = new GetOperateTranSeqSectionSiteRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOperateTranSeqSectionSiteAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetIdentifyFaceRp> GetOperateTranCustInfo(GetDetectFaceRt pRt) {
            var _rtn = new GetIdentifyFaceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetOperateTranCustInfoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranDtl_ByCustomerListRp> GetOperateTranDtl_ByCustomerList(GetOperateTranDtl_ByCustomerListRt pRt) {
            GetOperateTranDtl_ByCustomerListRp _rp = new GetOperateTranDtl_ByCustomerListRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranDtl_ByCustomerListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateLoacationGrpDtlRp> GetOperateLoacationGrpDtl(GetOperateLocationMappingRt pRt) {
            GetOperateLoacationGrpDtlRp _rp = new GetOperateLoacationGrpDtlRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateLoacationGrpDtlAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateLoacationGrpLstRp> OP_GetValue_GetOperateLoacationGrpLst(OP_GetValue_GetOperateLocationGrpLstRt pRt) {
            GetOperateLoacationGrpLstRp _rp = new GetOperateLoacationGrpLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.OP_GetValue_GetOperateLoacationGrpLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public GetOperateLoacationGrpLstRp OP_GetValue_GetOperateLoacationGrpLstNoWait(OP_GetValue_GetOperateLocationGrpLstRt pRt) {
            GetOperateLoacationGrpLstRp _rp = new GetOperateLoacationGrpLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.OP_GetValue_GetOperateLoacationGrpLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> OP_SetOperateLocationGrp(OP_SetOperateLocationGrpRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.OP_SetOperateLocationGrpAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetOperateGameSite(OP_SetOperateLocationGrpRt pRt, SetOperateLocationMappingRt pMappingRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOperateGameSiteAsync(pRt, pMappingRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<OnlyMsgRp> SetOperateLocationMapping(SetOperateLocationMappingRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOperateLocationMappingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<CheckOperateGameSiteRp> CheckOperateGameSite(CheckOperateGameSiteRt pRt) {
            CheckOperateGameSiteRp _rp = new CheckOperateGameSiteRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.CheckOperateGameSiteAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetShiftUser_SameOperateRp> GetShiftUser_SameOperate(GetShiftUser_SameOperateRt pRt) {
            GetShiftUser_SameOperateRp _rp = new GetShiftUser_SameOperateRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetShiftUser_SameOperateAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTranSectionTempRp> GetOperateTranSectionTemp(GetOperateTranSectionTempRt pRt) {
            GetOperateTranSectionTempRp _rp = new GetOperateTranSectionTempRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranSectionTempAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public GetOperateTranSectionTempForCheckRp GetOperateTranSectionTempForCheck(GetOperateTranSectionTempForCheckRt pRt) {
            GetOperateTranSectionTempForCheckRp _rp = new GetOperateTranSectionTempForCheckRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetOperateTranSectionTempForCheck(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetDocumentByRowIDRp> GetDocumentByRowID(GetDocumentByRowIDRt pRt) {
            GetDocumentByRowIDRp _rp = new GetDocumentByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetDocumentByRowIDAsync(pRt);
                    if (_rp.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rp.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByRowIDResult wResult in _rp.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            i++;
                        }
                        _rp.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetDocumentByCategoryTypeRp> GetDocumentByCategoryType(GetDocumentByCategoryTypeRt pRt) {
            GetDocumentByCategoryTypeRp _rp = new GetDocumentByCategoryTypeRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetDocumentByCategoryTypeAsync(pRt);
                    if (_rp.wLst != null) {
                        byte[][] _wByteFileLst = new byte[_rp.wLst.Count()][];
                        int i = 0;
                        foreach (GetDocumentByCategoryTypeResult wResult in _rp.wLst) {
                            Binary bin = wResult.wFileData;
                            _wByteFileLst[i] = bin.ToArray();
                            wResult.wFileDataByte = bin.ToArray();
                            i++;
                        }
                        _rp.wByteFileLst = _wByteFileLst;
                    }
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public SetDocumentRp SetDocument(SetDocumentRt pRt) {
            SetDocumentRp _rp = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    string[] _fileExt = { "JPG", "JPEG", "PNG" };
                    if (pRt.pDocumentModel.Any()) {
                        if (_fileExt.Contains(pRt.pDocumentModel.FirstOrDefault().wDocExt.ToUpper()) && pRt.bActionType == 'I')
                            pRt.pByteFile = Share.Utils.ResampleJPG(pRt.pByteFile);
                    }
                    _rp = _client.SetDocument(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetCustomerRp> GetCustomerAsync(GetCustomerRt pRt) {
            GetCustomerRp _rp = new GetCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCustomerAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetCustomerFilterRp> GetCustomerFilterAsync(GetCustomerFilterRt pRt) {
            GetCustomerFilterRp _rp = new GetCustomerFilterRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCustomerFilterAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<SetCustomerRp> SetCustomerAsync(SetCustomerRt pRt) {
            SetCustomerRp _rp = new SetCustomerRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetCustomerAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTranDtlCapitalRp> GetOperateTranDtlCapitalAsync(GetOperateTranDtlCapitalRt pRt) {
            GetOperateTranDtlCapitalRp _rp = new GetOperateTranDtlCapitalRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranDtlCapitalAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetSMSOperateCustStatusRp> GetSMSOperateCustStatusAsync(GetSMSOperateCustStatusRt pRt) {
            GetSMSOperateCustStatusRp _rp = new GetSMSOperateCustStatusRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetSMSOperateCustStatusAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }


        public GetOperateTranComp_ResendRp GetOperateTranComp_Resend(GetOperateTranComp_ResendRt pRt) {
            GetOperateTranComp_ResendRp _rp = new GetOperateTranComp_ResendRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetOperateTranComp_Resend(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateCustPhotoByDocumentRp> GetOperateCustPhotoByDocument(GetOperateCustPhotoByDocumentRt pRt) {
            GetOperateCustPhotoByDocumentRp _rp = new GetOperateCustPhotoByDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateCustPhotoByDocumentAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> SetOperateTranCustFace(SetOperateTranCustFaceRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOperateTranCustFaceAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetCustomerMappingByCustRIDRp> GetCustomerMappingByCustRID(GetCustomerMappingByCustRIDRt pRt) {
            GetCustomerMappingByCustRIDRp _rp = new GetCustomerMappingByCustRIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCustomerMappingByCustRIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetCustomerMappingLstRp> GetCustomerMappingLst(GetCustomerMappingLstRt pRt) {
            GetCustomerMappingLstRp _rp = new GetCustomerMappingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetCustomerMappingLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }
        public async Task<OnlyMsgRp> SetCustomerMapping(SetCustomerMappingRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetCustomerMappingAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTableHisListRp> GetOperateTableHisList(GetOperateTableHisListRt pRt) {
            GetOperateTableHisListRp _rp = new GetOperateTableHisListRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTableHisListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTableHis_ByRowIDRp> GetOperateTableHis_ByRowID(GetByRowIdRt pRt) {
            GetOperateTableHis_ByRowIDRp _rp = new GetOperateTableHis_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTableHis_ByRowIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> SetOperateTableHis(SetOperateTableHisRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetOperateTableHisAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        #region 調用WS_OP Service
        public async Task<GetRouteListRp> GetRouteList(GetRouteListRt pRt) {
            GetRouteListRp _rtn = new GetRouteListRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetRouteListAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        #endregion

        public async Task<GetFollowStaffLstRp> GetFollowStaffLst(GetFollowStaffLstRt pRt) {
            GetFollowStaffLstRp _rp = new GetFollowStaffLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetFollowStaffLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }
        public async Task<GetOperateTranFollowLstRp> GetOperateTranFollowLst(GetOperateTranFollowLstRt pRt) {
            GetOperateTranFollowLstRp _rp = new GetOperateTranFollowLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranFollowLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public GetOperateLocationMappingRp GetOperateLocationMapping(GetOperateLocationMappingRt pRt) {
            GetOperateLocationMappingRp _rp = new GetOperateLocationMappingRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetOperateLocationMapping(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> SetProcessOperateTranFollow(SetProcessOperateTranFollowRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessOperateTranFollowAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<SetOpFollowShiftRp> SetOpFollowShift(SetOpFollowShiftRt pRt) {
            SetOpFollowShiftRp _rp = new SetOpFollowShiftRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.SetOpFollowShiftAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOpFollowShiftLstRp> GetOpFollowShiftLst(GetOpFollowShiftLstRt pRt) {
            GetOpFollowShiftLstRp _rp = new GetOpFollowShiftLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOpFollowShiftLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOpFollowShift_ByRowIDRp> GetOpFollowShift_ByRowID(GetOpFollowShift_ByRowIDRt pRt) {
            GetOpFollowShift_ByRowIDRp _rp = new GetOpFollowShift_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOpFollowShift_ByRowIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public GetAllLookUpByTypeLstRp GetAllLookUpByTypeLst(GetAllLookUpByTypeLstRt pRt) {
            GetAllLookUpByTypeLstRp _rp = new GetAllLookUpByTypeLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = _client.GetAllLookUpByTypeLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOpFollowStaffLstForChooseRp> GetOpFollowStaffLstForChoose(GetOpFollowStaffLstForChooseRt pRt) {
            GetOpFollowStaffLstForChooseRp _rp = new GetOpFollowStaffLstForChooseRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOpFollowStaffLstForChooseAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }
        public OnlyMsgRp SetOpStaffLocationMovement(SetOpStaffLocationMovementRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetOpStaffLocationMovement(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetUsrListForOperateRp> GetUsrListForOperate(GetUsrListForOperateRt pRt) {
            GetUsrListForOperateRp _rp = new GetUsrListForOperateRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetUsrListForOperateAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public OnlyMsgRp SetProcessOpFollowStaff(SetProcessOpFollowStaffRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetProcessOpFollowStaff(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetOperateTranFollowAllMovementsByRefNoRp> GetOperateTranFollowAllMovementsByRefNo(GetOperateTranFollowAllMovementsByRefNoRt pRt) {
            GetOperateTranFollowAllMovementsByRefNoRp _rp = new GetOperateTranFollowAllMovementsByRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranFollowAllMovementsByRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTableHisListByRefNoRp> GetOperateTableHisListByRefNo(GetOperateTableHisListByRefNoRt pRt) {
            GetOperateTableHisListByRefNoRp _rp = new GetOperateTableHisListByRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTableHisListByRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetOperateTranFollowByRefNoRp> GetOperateTranFollowByRefNo(GetOperateTranFollowByRefNoRt pRt) {
            GetOperateTranFollowByRefNoRp _rp = new GetOperateTranFollowByRefNoRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetOperateTranFollowByRefNoAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public OnlyMsgRp SetProcessOperateTranFollowMovement(SetProcessOperateTranFollowMovementRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetProcessOperateTranFollowMovement(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }

        public async Task<GetMOpFollowShiftLstRp> GetMOpFollowShiftLst(GetMOpFollowShiftLstRt pRt) {
            GetMOpFollowShiftLstRp _rp = new GetMOpFollowShiftLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMOpFollowShiftLstAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<GetMOpFollowShift_ByRowIDRp> GetMOpFollowShift_ByRowID(GetMOpFollowShift_ByRowIDRt pRt) {
            GetMOpFollowShift_ByRowIDRp _rp = new GetMOpFollowShift_ByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rp = await _client.GetMOpFollowShift_ByRowIDAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rp;
        }

        public async Task<OnlyMsgRp> SetProcessMOpFollowShift(SetProcessMOpFollowShiftRt pRt) {
            var _rtn = new OnlyMsgRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetProcessMOpFollowShiftAsync(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }

            return _rtn;
        }
    }
}