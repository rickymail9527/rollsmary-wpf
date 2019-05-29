using CRM.Data.Infos.Marketing;
using CRM.Data.Infos.Report;
using CRM.Data.RequestModels.Marketing;
using CRM.Wcf.Interfaces;
using CRM.Wcf.ResponseModels.Marketing;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;

namespace CRM.Wcf.Services {
    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "MarketingService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select MarketingService.svc or MarketingService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class MarketingService : IMarketingService {


        #region ParentChild          

        public SetParentChildRp SetParentChild(SetParentChildRt pRt, ActionType type) {
            SetParentChildRp _rp = new SetParentChildRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetParentChild(pRt, type, ref _ErrCode, ref _msg);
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

        #endregion

        #region 工作場所管理
        public SetCounterRp SetCounter(SetCounterRt pRt, ActionType type) {
            SetCounterRp _rp = new SetCounterRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCounter(pRt, type, ref _ErrCode, ref _msg);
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

        public SetCounterDtlRp SetCounterDtl(SetCounterDtlRt pRt, ActionType type) {
            SetCounterDtlRp _rp = new SetCounterDtlRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCounterDtl(pRt, type, ref _ErrCode, ref _msg);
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

        #endregion

        #region 場館日誌       
        public SetDiaryRp SetDiary(SetDiaryRt pRt, ActionType type) {
            SetDiaryRp _rp = new SetDiaryRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetDiary(pRt, type, ref _ErrCode, ref _msg);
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
        #endregion

        #region 交更記錄

        public SetCounterShiftRp SetCounterShift(SetCounterShiftRt pRt, ActionType type) {
            SetCounterShiftRp _rp = new SetCounterShiftRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCounterShift(pRt, type, ref _ErrCode, ref _msg);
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

        #endregion

        #region 部門更期管理       
        public SetDeptShiftRp SetDeptShift(SetDeptShiftRt pRt, ActionType type) {
            SetDeptShiftRp _rp = new SetDeptShiftRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetDeptShift(pRt, type, ref _ErrCode, ref _msg);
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
        #endregion

        #region 股東上/下線服務管理       
        public SetAgentRequestSetRp SetAgentRequestSet(SetAgentRequestSetRt pRt, ActionType type) {
            SetAgentRequestSetRp _rp = new SetAgentRequestSetRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetAgentRequestSet(pRt, type, ref _ErrCode, ref _msg);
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
        #endregion

        #region 戶口會藉部相關資料管理       

        public SetAgentMembershipInfoRp SetAgentMembershipInfo(SetAgentMembershipInfoRt pRt, ActionType type) {
            SetAgentMembershipInfoRp _rp = new SetAgentMembershipInfoRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetAgentMembershipInfo(pRt, type, ref _ErrCode, ref _msg);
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

        #endregion

        #region 工作日誌管理        

        public SetWorkDiaryRp SetWorkDiary(SetWorkDiaryRt pRt, ActionType type) {
            SetWorkDiaryRp _rp = new SetWorkDiaryRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetWorkDiary(pRt, type, ref _ErrCode, ref _msg);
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

        public GetTaskSheetLst_BaseRp GetTaskSheetLst_Base(GetTaskSheetLst_BaseRt pRt) {
            GetTaskSheetLst_BaseRp _rp = new GetTaskSheetLst_BaseRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetTaskSheetLst_Base(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 客人/授權人喜好表記錄管理      

        public SetAuthCustHabitRp SetAuthCustHabit(SetAuthCustHabitRt pRt, ActionType type) {
            SetAuthCustHabitRp _rp = new SetAuthCustHabitRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetAuthCustHabit(pRt, type, ref _ErrCode, ref _msg);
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
        #endregion

        #region 客人/授權人之間的關係記錄
        public SetAuthCustRelationshipRp SetAuthCustRelationship(SetAuthCustRelationshipRt pRt, ActionType type) {
            SetAuthCustRelationshipRp _rp = new SetAuthCustRelationshipRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetAuthCustRelationship(pRt, type, ref _ErrCode, ref _msg);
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
        #endregion

        #region 約會管理
        public GetContactTranLstRp GetContactTranLst(GetContactTranLstRt pRt) {
            GetContactTranLstRp _rp = new GetContactTranLstRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetContactTranLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetContactTranRp GetContactTran(GetContactTranRt pRt) {
            GetContactTranRp _rp = new GetContactTranRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetContactTran(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetContactTranUsrRp GetContactTranUsr(GetContactTranUsrRt pRt) {
            GetContactTranUsrRp _rp = new GetContactTranUsrRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetContactTranUsr(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetContactTranParticipantRp GetContactTranParticipant(GetContactTranParticipantRt pRt) {
            GetContactTranParticipantRp _rp = new GetContactTranParticipantRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetContactTranParticipant(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public SetContactTranRp SetContactTran(SetContactTranRt pRt) {
            SetContactTranRp _rp = new SetContactTranRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetContactTran(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        public GetContactTranUsrLstRp GetContactTranUsrLst(GetContactTranUsrLstRt pRt) {
            GetContactTranUsrLstRp _rp = new GetContactTranUsrLstRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetContactTranUsrLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public GetContactTranParticipantLstRp GetContactTranParticipantLst(GetContactTranParticipantLstRt pRt) {
            GetContactTranParticipantLstRp _rp = new GetContactTranParticipantLstRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetContactTranParticipantLst(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public SetContactTranUsrRp SetContactTranUsr(SetContactTranUsrRt pRt) {
            SetContactTranUsrRp _rp = new SetContactTranUsrRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                pRt.bMainCompNo = LoginInfo.wCompMainNo;
                _rp.wLst = _info.SetContactTranUsr(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }


        public SetContactTranParticipantRp SetContactTranParticipant(SetContactTranParticipantRt pRt) {
            SetContactTranParticipantRp _rp = new SetContactTranParticipantRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                pRt.bMainCompNo = LoginInfo.wCompMainNo;
                _rp.wLst = _info.SetContactTranParticipant(pRt, ref _ErrCode, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }

        public GetDocumentByRefTableRp GetDocumentByRefTable(GetDocumentByRefTableRt pRt) {
            GetDocumentByRefTableRp _rp = new GetDocumentByRefTableRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.pLst = _info.GetDocumentByRefTable(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.pLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.pLst = null;
            }
            return _rp;
        }
        public GetAdviceRefNoLstRp GetAdviceRefNoLst() {
            GetAdviceRefNoLstRp _rp = new GetAdviceRefNoLstRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAdviceRefNoLst(ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region 節目管理
        public GetCorpEventLstRp GetCorpEventLst(GetCorpEventLstRt rt) {
            GetCorpEventLstRp _rp = new GetCorpEventLstRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCorpEventLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCorpEventAgentLstRp GetCorpEventAgentLst(GetCorpEventAgentLstRt rt) {
            GetCorpEventAgentLstRp _rp = new GetCorpEventAgentLstRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCorpEventAgentLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCorpEventGuestLstRp GetCorpEventGuestLst(GetCorpEventGuestLstRt rt) {
            GetCorpEventGuestLstRp _rp = new GetCorpEventGuestLstRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCorpEventGuestLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCorpEventRp GetCorpEvent(GetCorpEventRt rt) {
            GetCorpEventRp _rp = new GetCorpEventRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCorpEvent(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetCorpEventRp SetCorpEvent(SetCorpEventRt pRt, ActionType type) {
            SetCorpEventRp _rp = new SetCorpEventRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCorpEvent(pRt, type, ref _ErrCode, ref _msg);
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
        public GetCorpEventAgentRp GetCorpEventAgent(GetCorpEventAgentRt rt) {
            GetCorpEventAgentRp _rp = new GetCorpEventAgentRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCorpEventAgent(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCorpEventGuestRp GetCorpEventGuest(GetCorpEventGuestRt rt) {
            GetCorpEventGuestRp _rp = new GetCorpEventGuestRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCorpEventGuest(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetCorpEventAgentRp SetCorpEventAgent(SetCorpEventAgentRt pRt, ActionType type) {
            SetCorpEventAgentRp _rp = new SetCorpEventAgentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCorpEventAgent(pRt, type, ref _ErrCode, ref _msg);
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
        public SetCorpEventGuestRp SetCorpEventGuest(SetCorpEventGuestRt pRt, ActionType type) {
            SetCorpEventGuestRp _rp = new SetCorpEventGuestRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCorpEventGuest(pRt, type, ref _ErrCode, ref _msg);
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

        public GetAgentLstByAngentCodeLstRp GetAgentLstByAngentCodeLst(GetAgentLstByAngentCodeLstRt pRt) {
            var _rp = new GetAgentLstByAngentCodeLstRp();
            string _msg = string.Empty;

            try {
                var _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentLstByAngentCodeLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception ex) {
                _rp.msg = (ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public SetCorpEventImportRp SetCorpEventImport(SetCorpEventImportRt pRt) {
            SetCorpEventImportRp _rp = new SetCorpEventImportRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetCorpEventImport(pRt, ref _ErrCode, ref _msg);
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

        public GetCorpEventReportRp GetCorpEventReport(GetCorpEventReportRt pRt) {
            var _rp = new GetCorpEventReportRp();
            var _msg = string.Empty;

            try {
                var _info = new ReportInfo();
                _rp.wData = _info.GetCorpEventReport(pRt.pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }
        #endregion

        #region "送禮/特批"
        public GetGiftRp GetGift(GetGiftRt rt) {
            GetGiftRp _rp = new GetGiftRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetGift(rt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetGiftLstRp GetGiftLst(GetGiftLstRt rt) {
            GetGiftLstRp _rp = new GetGiftLstRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetGiftLst(rt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetRoomBookingRefNoForMarketingRp GetRoomBookingRefNoForMarketing(GetRoomBookingRefNoForMarketingRt pRt) {
            GetRoomBookingRefNoForMarketingRp _rp = new GetRoomBookingRefNoForMarketingRp();

            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetRoomBookingRefNoForMarketing(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetGiftRp SetGift(SetGiftRt pRt) {
            SetGiftRp _rp = new SetGiftRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetGift(pRt, ref _ErrCode, ref _msg);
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

        public GetRptGiftRp GetRptGift(GetRptGiftRt pRt) {
            var _rp = new GetRptGiftRp();
            var _msg = string.Empty;

            try {
                var _filterLst = new Dictionary<string, string> {
                    { "pAgentCodeIn", pRt.pAgentCodeIn },
                    { "pDateFrom", pRt.pDateFrom?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pDateTo", pRt.pDateTo?.ToString("yyyy-MM-dd HH:mm:ss")},
                    { "pReqCounterRid", $"{pRt.pReqCounterRid}"},
                    { "pType", pRt.pType },
                    { "pDeptCd", pRt.pDeptCd },
                    { "pReasonCd", pRt.pReasonCd },
                    { "pIsReceived", $"{pRt.pIsReceived}" },
                    { "pStatus", $"{pRt.pStatus}" }
                };

                var pXMLFilter = $"<Filter {string.Join(" ", _filterLst.Select(x => $"{x.Key}=\"{x.Value}\""))}/>";

                var _info = new ReportInfo();
                _rp.wData = _info.GetGiftReport(pXMLFilter, pRt.pLangCd, ref _msg);
                _rp.msg = string.IsNullOrWhiteSpace(_msg) ? "OK" : _msg;
            } catch (Exception e) {
                _rp.msg = $"{e.Message}{_msg}";
                _rp.wData = null;
            }

            return _rp;
        }
        #endregion

        #region 喜好選項
        public GetPreferenceOptionsRp GetPreferenceOptions(GetPreferenceOptionsRt pRt) {
            GetPreferenceOptionsRp _rp = new GetPreferenceOptionsRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetPreferenceOptions(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPreferenceOptionsLstRp GetPreferenceOptionsLst(GetPreferenceOptionsLstRt pRt) {
            GetPreferenceOptionsLstRp _rp = new GetPreferenceOptionsLstRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetPreferenceOptionsLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetPreferenceOptionsRp SetPreferenceOptions(SetPreferenceOptionsRt pRt) {
            SetPreferenceOptionsRp _rp = new SetPreferenceOptionsRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetPreferenceOptions(pRt, ref _errCode, ref _msg);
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
        #endregion

        #region 客戶喜好調查表
        public GetAgentPreferenceByRefTableRp GetAgentPreferenceByRefTable(GetAgentPreferenceByRefTableRt pRt) {
            GetAgentPreferenceByRefTableRp _rp = new GetAgentPreferenceByRefTableRp();
            string _msg = string.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentPreferenceByRefTable(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentPreferenceRp GetAgentPreference(GetAgentPreferenceRt pRt) {
            GetAgentPreferenceRp _rp = new GetAgentPreferenceRp();
            string _msg = string.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentPreference(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetAgentPreferenceRp SetAgentPreference(SetAgentPreferenceRt pRt) {
            SetAgentPreferenceRp _rp = new SetAgentPreferenceRp();
            string _msg = string.Empty;
            int? _errCode = 0;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.SetAgentPreference(pRt, ref _errCode, ref _msg);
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

        public GetAgentPersonByAgentCodeInLstRp GetAgentPersonByAgentCodeInLst(GetAgentPersonByAgentCodeInLstRt pRt) {
            GetAgentPersonByAgentCodeInLstRp _rp = new GetAgentPersonByAgentCodeInLstRp();
            string _msg = string.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetAgentPersonByAgentCodeIn(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region 推廣訊息
        public GetPromotionSMSAgentLstRp GetPromotionSMSAgentLst(GetPromotionSMSAgentLstRt pRt) {
            GetPromotionSMSAgentLstRp _rp = new GetPromotionSMSAgentLstRp();
            string _msg = string.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetPromotionSMSAgentLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetPromotionSMSAgentByAgentCodeLstRp GetPromotionSMSAgentByAgentCodeLst(GetPromotionSMSAgentByAgentCodeLstRt pRt) {
            var _rp = new GetPromotionSMSAgentByAgentCodeLstRp();
            string _msg = string.Empty;

            try {
                var _info = new MarketingInfo();
                _rp.wLst = _info.GetPromotionSMSAgentByAgentCodeLst(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception ex) {
                _rp.msg = (ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region Document
        public SetDocumentRp CRMSetDocument(SetDocumentRt pRt) {
            SetDocumentRp _rp = new SetDocumentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.CRMSetDocument(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetDocumentByRowIDRp GetCRMDocumentByRowID(GetDocumentByRowIDRt pRt) {
            GetDocumentByRowIDRp _rp = new GetDocumentByRowIDRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetCRMDocumentByRowID(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion

        #region User Maser
        public GetUsers_ByDeptRp GetUsers_ByDept(GetUsers_ByDeptRt pRt) {
            GetUsers_ByDeptRp _rp = new GetUsers_ByDeptRp();
            string _msg = String.Empty;
            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetUsers_ByDept(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }
            return _rp;
        }
        #endregion

        #region 活動代碼
        public GetEventCodeListRp GetEventCodeList(GetEventCodeListRt pRt) {
            GetEventCodeListRp _rp = new GetEventCodeListRp();
            string _msg = String.Empty;

            try {
                MarketingInfo _info = new MarketingInfo();
                _rp.wLst = _info.GetEventCodeList(pRt, ref _msg).ToList();
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;

            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        #endregion
    }
}
