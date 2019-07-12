using CRM.Marketing.MarketingService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Threading.Tasks;

namespace CRM.Marketing.Service {
    public class MarketingRepository : IMarketingRepository {
        private MarketingServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            MarketingServiceClient _client = new MarketingServiceClient(_certBaseBinding, ConnectionSet.CRM_MarketingEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<MarketingService.IMarketingService>.Configure(_client);
            //MarketingServiceClient _client = new MarketingServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IMarketingService>(_client);
            return _client;
        }

        #region 約會管理
        public GetContactTranLstRp GetContactTranLst(GetContactTranLstRt GetContactTranLstRt) {
            GetContactTranLstRp _rtn = new GetContactTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetContactTranLst(GetContactTranLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetContactTranLstRp> GetContactTranLstAsync(GetContactTranLstRt GetContactTranLstRt) {
            GetContactTranLstRp _rtn = new GetContactTranLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetContactTranLstAsync(GetContactTranLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetContactTranRp GetContactTran(GetContactTranRt GetContactTranRt) {
            GetContactTranRp _rtn = new GetContactTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetContactTran(GetContactTranRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetContactTranRp> GetContactTranAsync(GetContactTranRt pRt) {
            GetContactTranRp _rtn = new GetContactTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetContactTranAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetContactTranRp SetContactTran(SetContactTranRt SetContactTranRt) {
            SetContactTranRp _rtn = new SetContactTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetContactTran(SetContactTranRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }
        public async Task<SetContactTranRp> SetContactTranAsync(SetContactTranRt SetContactTranRt) {
            SetContactTranRp _rtn = new SetContactTranRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetContactTranAsync(SetContactTranRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }
        public GetContactTranUsrRp GetContactTranUsr(GetContactTranUsrRt GetContactTranUsrRt) {
            GetContactTranUsrRp _rtn = new GetContactTranUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetContactTranUsr(GetContactTranUsrRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetContactTranUsrRp> GetContactTranUsrAsync(GetContactTranUsrRt pRt) {
            GetContactTranUsrRp _rtn = new GetContactTranUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetContactTranUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetContactTranParticipantRp GetContactTranParticipant(GetContactTranParticipantRt GetContactTranParticipantRt) {
            GetContactTranParticipantRp _rtn = new GetContactTranParticipantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetContactTranParticipant(GetContactTranParticipantRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetContactTranParticipantRp> GetContactTranParticipantAsync(GetContactTranParticipantRt pRt) {
            GetContactTranParticipantRp _rtn = new GetContactTranParticipantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetContactTranParticipantAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetContactTranUsrLstRp GetContactTranUsrLst(GetContactTranUsrLstRt GetContactTranUsrLstRt) {
            GetContactTranUsrLstRp _rtn = new GetContactTranUsrLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetContactTranUsrLst(GetContactTranUsrLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetContactTranUsrLstRp> GetContactTranUsrLstAsync(GetContactTranUsrLstRt pRt) {
            GetContactTranUsrLstRp _rtn = new GetContactTranUsrLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetContactTranUsrLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetContactTranParticipantLstRp GetContactTranParticipantLst(GetContactTranParticipantLstRt GetContactTranParticipantLstRt) {
            GetContactTranParticipantLstRp _rtn = new GetContactTranParticipantLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetContactTranParticipantLst(GetContactTranParticipantLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetContactTranParticipantLstRp> GetContactTranParticipantLstAsync(GetContactTranParticipantLstRt pRt) {
            GetContactTranParticipantLstRp _rtn = new GetContactTranParticipantLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetContactTranParticipantLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetContactTranParticipantRp SetContactTranParticipant(SetContactTranParticipantRt SetContactTranParticipantRt) {
            SetContactTranParticipantRp _rtn = new SetContactTranParticipantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetContactTranParticipant(SetContactTranParticipantRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetContactTranParticipantRp> SetContactTranParticipantAsync(SetContactTranParticipantRt pRt) {
            SetContactTranParticipantRp _rtn = new SetContactTranParticipantRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetContactTranParticipantAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetContactTranUsrRp SetContactTranUsr(SetContactTranUsrRt SetContactTranUsrRt) {
            SetContactTranUsrRp _rtn = new SetContactTranUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetContactTranUsr(SetContactTranUsrRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<SetContactTranUsrRp> SetContactTranUsrAsync(SetContactTranUsrRt pRt) {
            SetContactTranUsrRp _rtn = new SetContactTranUsrRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.SetContactTranUsrAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt) {
            GetDocumentByRefTableRp _rtn = new GetDocumentByRefTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetDocumentByRefTable(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetDocumentByRefTableRp> GetDocumentByRefTableAsync(GetDocumentByRefTableRt pRt) {
            GetDocumentByRefTableRp _rtn = new GetDocumentByRefTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetDocumentByRefTableAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetAdviceRefNoLstRp GetAdviceRefNoLst() {
            GetAdviceRefNoLstRp _rtn = new GetAdviceRefNoLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAdviceRefNoLst();
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 節目管理
        public GetCorpEventLstRp GetCorpEventLst(GetCorpEventLstRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetCorpEventLst(pRt);
                } catch (Exception e) {
                    throw e;
                }
            }
        }
        public async Task<GetCorpEventRp> GetCorpEventAsync(GetCorpEventRt pRt) {
            GetCorpEventRp _rtn = new GetCorpEventRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCorpEventAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetCorpEventAgentLstRp> GetCorpEventAgentLstAsync(GetCorpEventAgentLstRt pRt) {
            GetCorpEventAgentLstRp _rtn = new GetCorpEventAgentLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCorpEventAgentLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetCorpEventGuestLstRp> GetCorpEventGuestLstAsync(GetCorpEventGuestLstRt pRt) {
            GetCorpEventGuestLstRp _rtn = new GetCorpEventGuestLstRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCorpEventGuestLstAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetCorpEventRp SetCorpEvent(SetCorpEventRt pRt, ActionType pType) {
            SetCorpEventRp _rtn = new SetCorpEventRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetCorpEvent(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }
        public async Task<GetCorpEventGuestRp> GetCorpEventGuestAsync(GetCorpEventGuestRt pRt) {
            GetCorpEventGuestRp _rtn = new GetCorpEventGuestRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCorpEventGuestAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetCorpEventAgentRp> GetCorpEventAgentAsync(GetCorpEventAgentRt pRt) {
            GetCorpEventAgentRp _rtn = new GetCorpEventAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _client.GetCorpEventAgentAsync(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetCorpEventAgentRp SetCorpEventAgent(SetCorpEventAgentRt pRt, ActionType pType) {
            SetCorpEventAgentRp _rtn = new SetCorpEventAgentRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetCorpEventAgent(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }
        public SetCorpEventGuestRp SetCorpEventGuest(SetCorpEventGuestRt pRt, ActionType pType) {
            SetCorpEventGuestRp _rtn = new SetCorpEventGuestRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetCorpEventGuest(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }

        public GetAgentLstByAngentCodeLstRp GetAgentLstByAngentCodeLst(GetAgentLstByAngentCodeLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetAgentLstByAngentCodeLst(pRt);
            }
        }
        public SetCorpEventImportRp SetCorpEventImport(SetCorpEventImportRt pRt) {
            SetCorpEventImportRp _rtn = new SetCorpEventImportRp();
            using (var _client = CreateClient()) {
                try {
                    pRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = _client.SetCorpEventImport(pRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;

        }

        public GetCorpEventReportRp GetCorpEventReport(GetCorpEventReportRt pRt) {
            using (var _client = CreateClient()) {
                try {
                    return _client.GetCorpEventReport(pRt);
                } catch (Exception e) {
                    throw e;
                }
            }
        }
        #endregion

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

        public GetRoomBookingRefNoForMarketingRp GetRoomBookingRefNoForMarketing(GetRoomBookingRefNoForMarketingRt pRt) {
            GetRoomBookingRefNoForMarketingRp _rtn = new GetRoomBookingRefNoForMarketingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetRoomBookingRefNoForMarketing(pRt);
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

        #region 喜好選項管理
        public GetPreferenceOptionsLstRp GetPreferenceOptionsLst(GetPreferenceOptionsLstRt pRt) {
            GetPreferenceOptionsLstRp _rtn = new GetPreferenceOptionsLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPreferenceOptionsLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetPreferenceOptionsRp GetPreferenceOptions(GetPreferenceOptionsRt pRt) {
            GetPreferenceOptionsRp _rtn = new GetPreferenceOptionsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPreferenceOptions(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetPreferenceOptionsRp SetPreferenceOptions(SetPreferenceOptionsRt pRt) {
            SetPreferenceOptionsRp _rtn = new SetPreferenceOptionsRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPreferenceOptions(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 客戶喜好調查表
        public GetAgentPreferenceByRefTableRp GetAgentPreferenceByRefTable(GetAgentPreferenceByRefTableRt pRt) {
            GetAgentPreferenceByRefTableRp _rtn = new GetAgentPreferenceByRefTableRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentPreferenceByRefTable(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public SetAgentPreferenceRp SetAgentPreference(SetAgentPreferenceRt pRt) {
            SetAgentPreferenceRp _rtn = new SetAgentPreferenceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAgentPreference(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetAgentPersonByAgentCodeInLstRp GetAgentPersonByAgentCodeInLst(GetAgentPersonByAgentCodeInLstRt pRt) {
            GetAgentPersonByAgentCodeInLstRp _rtn = new GetAgentPersonByAgentCodeInLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentPersonByAgentCodeInLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 推廣訊息
        public GetPromotionSMSAgentLstRp GetPromotionSMSAgentLst(GetPromotionSMSAgentLstRt pRt) {
            GetPromotionSMSAgentLstRp _rtn = new GetPromotionSMSAgentLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPromotionSMSAgentLst(pRt);
                } catch (Exception _ex) {
                    throw _ex;
                }
            }
            return _rtn;
        }

        public GetPromotionSMSAgentByAgentCodeLstRp GetPromotionSMSAgentByAgentCodeLst(GetPromotionSMSAgentByAgentCodeLstRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetPromotionSMSAgentByAgentCodeLst(pRt);
            }
        }
        #endregion

        #region Document
        public SetDocumentRp SetDocument(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.CRMSetDocument(pSetDocumentRt);
                } catch (Exception) {
                    throw;
                }
            }

            return _rtn;
        }

        public async Task<SetDocumentRp> SetDocumentAsync(SetDocumentRt pSetDocumentRt) {
            SetDocumentRp _rtn = new SetDocumentRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.CRMSetDocumentAsync(pSetDocumentRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetDocumentByRowIDRp GetDocumentByRowID(GetDocumentByRowIDRt pGetDocumentByRowIDRt) {
            GetDocumentByRowIDRp _rtn = new GetDocumentByRowIDRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCRMDocumentByRowID(pGetDocumentByRowIDRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 工作日誌
        public GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt GetTaskSheetLst_BaseRt) {
            GetTaskSheetLst_BaseRp _rtn = new GetTaskSheetLst_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetTaskSheetLst_BaseRp> GetTaskSheetLst_BaseAsync(GetTaskSheetLst_BaseRt GetTaskSheetLst_BaseRt) {
            GetTaskSheetLst_BaseRp _rtn = new GetTaskSheetLst_BaseRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetTaskSheetLst_BaseAsync(GetTaskSheetLst_BaseRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region User Master
        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt GetUsers_ByDeptRt) {
            GetUsers_ByDeptRp _rtn = new GetUsers_ByDeptRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetUsers_ByDept(GetUsers_ByDeptRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 活動代碼
        public GetEventCodeListRp GetEventCodeList(GetEventCodeListRt Rt) {
            GetEventCodeListRp _rtn = new GetEventCodeListRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetEventCodeList(Rt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion
    }
}
