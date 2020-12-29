using RollsMary.Data;
using RollsMary.Data.DataContext.CreditControlContext;
using RollsMary.Data.Infos.CreditControl;
using RollsMary.Data.RequestModels;
using RollsMary.Data.RequestModels.CreditControl;
using RollsMary.Share.Global.Constants;
using RollsMary.Wcf.Helpers;
using RollsMary.Wcf.ResponseModels.CreditControl;
using System;
using System.Collections.Generic;
using System.Linq;
using System.ServiceModel;

namespace RollsMary.Wcf.Services {

    // NOTE: You can use the "Rename" command on the "Refactor" menu to change the class name "RollsMaryService" in code, svc and config file together.
    // NOTE: In order to launch WCF Test Client for testing this service, please select RollsMaryService.svc or RollsMaryService.svc.cs at the Solution Explorer and start debugging.
    [ServiceBehavior(AddressFilterMode = AddressFilterMode.Any)]
    public class CreditControlService : Interfaces.ICreditControlService {

        public GetCreditControlAgentListRp GetCreditControlAgentList(GetCreditControlAgentListRt pRt) {
            GetCreditControlAgentListRp _rp = new GetCreditControlAgentListRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetCreditControlAgentListV2Rp GetCreditControlAgentListV2(GetCreditControlAgentListV2Rt pRt) {
            GetCreditControlAgentListV2Rp _rp = new GetCreditControlAgentListV2Rp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentListV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetCreditControlAgentContactHistoryRp GetCreditControlAgentContactHistory(GetCreditControlAgentContactHistoryRt pRt) {
            GetCreditControlAgentContactHistoryRp _rp = new GetCreditControlAgentContactHistoryRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentContactHistory(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentContactHistoryV2Rp GetCreditControlAgentContactHistoryV2(GetCreditControlAgentContactHistoryV2Rt pRt) {
            GetCreditControlAgentContactHistoryV2Rp _rp = new GetCreditControlAgentContactHistoryV2Rp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentContactHistoryV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentContactPersonRp GetCreditControlAgentContactPerson(GetCreditControlAgentContactPersonRt pRt) {
            GetCreditControlAgentContactPersonRp _rp = new GetCreditControlAgentContactPersonRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentContactPerson(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentDocumentRp GetCreditControlAgentDocument(GetCreditControlAgentDocumentRt pRt) {
            GetCreditControlAgentDocumentRp _rp = new GetCreditControlAgentDocumentRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentDocument(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentIOUOutstandingRp GetCreditControlAgentIOUOutstanding(GetCreditControlAgentIOUOutstandingRt pRt) {
            GetCreditControlAgentIOUOutstandingRp _rp = new GetCreditControlAgentIOUOutstandingRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentIOUOutstanding(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlContact_ByRowIDRp GetCreditControlContact_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCreditControlContact_ByRowIDRp _rp = new GetCreditControlContact_ByRowIDRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlContact_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlContact_ByAgentCodeInRp GetCreditControlContact_ByAgentCodeIn(GetCreditControlContact_ByAgentCodeInRt pRt) {
            GetCreditControlContact_ByAgentCodeInRp _rp = new GetCreditControlContact_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlContact_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_AgentCreditRp GetCreditControl_AgentCredit(GetCreditControl_AgentCreditRt pRt) {
            GetCreditControl_AgentCreditRp _rp = new GetCreditControl_AgentCreditRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_AgentCredit(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentIOUReturnRp GetCreditControlAgentIOUReturn(GetCreditControlAgentIOUOutstandingRt pRt) {
            GetCreditControlAgentIOUReturnRp _rp = new GetCreditControlAgentIOUReturnRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentIOUReturn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlBookmarkRp GetCreditControlBookmark(GetCreditControlBookmarkRt pRt) {
            GetCreditControlBookmarkRp _rp = new GetCreditControlBookmarkRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlBookmark(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentStoreRp GetCreditControlAgentStore(GetCreditControlAgentIOUOutstandingRt pRt) {
            GetCreditControlAgentStoreRp _rp = new GetCreditControlAgentStoreRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentStore(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgent_PenaltyRp GetCreditControlAgent_Penalty(GetCreditControlAgent_PenaltyRt pRt) {
            GetCreditControlAgent_PenaltyRp _rp = new GetCreditControlAgent_PenaltyRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgent_Penalty(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_FreezeRp GetCreditControl_Freeze(GetCreditControl_FreezeRt pRt) {
            GetCreditControl_FreezeRp _rp = new GetCreditControl_FreezeRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_Freeze(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_FreezeV2Rp GetCreditControl_FreezeV2(GetCreditControl_FreezeRt pRt) {
            GetCreditControl_FreezeV2Rp _rp = new GetCreditControl_FreezeV2Rp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_FreezeV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_FreezeDtlRp GetCreditControl_FreezeDtl(GetCreditControl_FreezeDtlRt pRt) {
            GetCreditControl_FreezeDtlRp _rp = new GetCreditControl_FreezeDtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_FreezeDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAssessRp GetCreditControlAssess(GetCreditControlAssessRt pRt) {
            GetCreditControlAssessRp _rp = new GetCreditControlAssessRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAssess(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAssessV2Rp GetCreditControlAssessV2(GetCreditControlAssessV2Rt pRt) {
            GetCreditControlAssessV2Rp _rp = new GetCreditControlAssessV2Rp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAssessV2(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAssess_ByRowIDRp GetCreditControlAssess_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCreditControlAssess_ByRowIDRp _rp = new GetCreditControlAssess_ByRowIDRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAssess_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentRp GetCreditControlAgent(GetCreditControlAgentRt pRt) {
            GetCreditControlAgentRp _rp = new GetCreditControlAgentRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgent(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_AgentAuthRp GetCreditControl_AgentAuth(GetCreditControl_AgentAuthRt pRt) {
            GetCreditControl_AgentAuthRp _rp = new GetCreditControl_AgentAuthRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_AgentAuth(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_BAmountByCurrCodeRp GetCreditControl_BAmountByCurrCode(GetCreditControl_BAmountByCurrCodeRt pRt) {
            GetCreditControl_BAmountByCurrCodeRp _rp = new GetCreditControl_BAmountByCurrCodeRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_BAmountByCurrCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_AmountByCurrCodeRp GetCreditControl_AmountByCurrCode(GetCreditControl_AmountByCurrCodeRt pRt) {
            GetCreditControl_AmountByCurrCodeRp _rp = new GetCreditControl_AmountByCurrCodeRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_AmountByCurrCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_HoldChipAmtByCurrCodeRp GetCreditControl_HoldChipAmtByCurrCode(GetCreditControl_HoldChipAmtByCurrCodeRt pRt) {
            GetCreditControl_HoldChipAmtByCurrCodeRp _rp = new GetCreditControl_HoldChipAmtByCurrCodeRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_HoldChipAmtByCurrCode(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_ChipTran_DtlRp GetCreditControl_ChipTran_Dtl(GetCreditControl_ChipTran_DtlRt pRt) {
            GetCreditControl_ChipTran_DtlRp _rp = new GetCreditControl_ChipTran_DtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_ChipTran_Dtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetCreditControl_CapitalTran_DtlRp GetCreditControl_CapitalTran_Dtl(GetCreditControl_CapitalTran_DtlRt pRt) {
            GetCreditControl_CapitalTran_DtlRp _rp = new GetCreditControl_CapitalTran_DtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_CapitalTran_Dtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_CommDtlRp GetCreditControl_CommDtl(GetCreditControl_CommDtlRt pRt) {
            GetCreditControl_CommDtlRp _rp = new GetCreditControl_CommDtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_CommDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetChipTranRp GetChipTran(GetChipTranRt pRt) {
            GetChipTranRp _rp = new GetChipTranRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetChipTran(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgent_UpLvlRp GetCreditControlAgent_UpLvl(GetCreditControlAgent_UpLvlRt pRt) {
            GetCreditControlAgent_UpLvlRp _rp = new GetCreditControlAgent_UpLvlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgent_UpLvl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgent_UpLvl_AgentLevelRp GetCreditControlAgent_UpLvl_AgentLevel(GetCreditControlAgent_UpLvl_AgentLevelRt pRt) {
            GetCreditControlAgent_UpLvl_AgentLevelRp _rp = new GetCreditControlAgent_UpLvl_AgentLevelRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgent_UpLvl_AgentLevel(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgent_UpLvl_DtlRp GetCreditControlAgent_UpLvl_Dtl(GetCreditControlAgent_UpLvl_DtlRt pRt) {
            GetCreditControlAgent_UpLvl_DtlRp _rp = new GetCreditControlAgent_UpLvl_DtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgent_UpLvl_Dtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetMonthlyInterestRp GetMonthlyInterest(GetMonthlyInterestRt pRt) {
            GetMonthlyInterestRp _rp = new GetMonthlyInterestRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetMonthlyInterest(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentRollingRp GetCreditControlAgentRolling(GetCreditControlAgentRollingRt pRt) {
            GetCreditControlAgentRollingRp _rp = new GetCreditControlAgentRollingRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentRolling(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerDtlRp GetCreditControlMarkerDtl(GetCreditControlMarkerDtlRt pRt) {
            GetCreditControlMarkerDtlRp _rp = new GetCreditControlMarkerDtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerSummaryRp GetCreditControlMarkerSummary(GetCreditControlMarkerSummaryRt pRt) {
            GetCreditControlMarkerSummaryRp _rp = new GetCreditControlMarkerSummaryRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerSummaryDtlRp GetCreditControlMarkerSummaryDtl(GetCreditControlMarkerSummaryDtlRt pRt) {
            GetCreditControlMarkerSummaryDtlRp _rp = new GetCreditControlMarkerSummaryDtlRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerSummaryDtl(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerReturnProportionChartRp GetCreditControlMarkerReturnProportionChart(GetCreditControlMarkerReturnProportionChartRt pRt) {
            GetCreditControlMarkerReturnProportionChartRp _rp = new GetCreditControlMarkerReturnProportionChartRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerReturnProportionChart(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerReturnExpireDtlProportionChartRp GetCreditControlMarkerReturnExpireDtlProportionChart(GetCreditControlMarkerReturnExpireDtlProportionChartRt pRt) {
            GetCreditControlMarkerReturnExpireDtlProportionChartRp _rp = new GetCreditControlMarkerReturnExpireDtlProportionChartRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerReturnExpireDtlProportionChart(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerReturnChartRp GetCreditControlMarkerReturnChart(GetCreditControlMarkerReturnChartRt pRt) {
            GetCreditControlMarkerReturnChartRp _rp = new GetCreditControlMarkerReturnChartRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerReturnChart(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_AllIOUTraceRp GetCreditControl_AllIOUTrace(GetCreditControl_AllIOUTraceRt pRt) {
            GetCreditControl_AllIOUTraceRp _rp = new GetCreditControl_AllIOUTraceRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_AllIOUTrace(pRt.pAgentCodeIn, pRt.pDnAgentCodeIn, pRt.pShow2ndShareIOU, pRt.pStartDateTime, pRt.pIncludeTraceType, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlCustWinLossTranListRp GetCreditControlCustWinLossTranList(GetCreditControlCustWinLossTranListRt pRt) {
            GetCreditControlCustWinLossTranListRp _rp = new GetCreditControlCustWinLossTranListRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlCustWinLossTranList(pRt.pAgentCodeIn, pRt.pLineGrp, pRt.pStartDate, pRt.pEndDate, pRt.pPlayType, pRt.pChipType, pRt.pIncludeDownLine, pRt.bSort, pRt.bPageSize, pRt.bPageNum, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlNotice_ByAgentCodeInRp GetCreditControlNotice_ByAgentCodeIn(GetCreditControlNotice_ByAgentCodeInRt pRt) {
            GetCreditControlNotice_ByAgentCodeInRp _rp = new GetCreditControlNotice_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlNotice_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlPenaltyProblem_ByAgentCodeInRp GetCreditControlPenaltyProblem_ByAgentCodeIn(GetCreditControlPenaltyProblem_ByAgentCodeInRt pRt) {
            GetCreditControlPenaltyProblem_ByAgentCodeInRp _rp = new GetCreditControlPenaltyProblem_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlPenaltyProblem_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlTmpCredit_ByAgentCodeInRp GetCreditControlTmpCredit_ByAgentCodeIn(GetCreditControlTmpCredit_ByAgentCodeInRt pRt) {
            GetCreditControlTmpCredit_ByAgentCodeInRp _rp = new GetCreditControlTmpCredit_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlTmpCredit_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlNotice_ByRowIDRp GetCreditControlNotice_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCreditControlNotice_ByRowIDRp _rp = new GetCreditControlNotice_ByRowIDRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlNotice_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlPenaltyProblem_ByRowIDRp GetCreditControlPenaltyProblem_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCreditControlPenaltyProblem_ByRowIDRp _rp = new GetCreditControlPenaltyProblem_ByRowIDRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlPenaltyProblem_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlTmpCredit_ByRowIDRp GetCreditControlTmpCredit_ByRowID(RollsMary.Data.RequestModels.GetByRowIdRt pRt) {
            GetCreditControlTmpCredit_ByRowIDRp _rp = new GetCreditControlTmpCredit_ByRowIDRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlTmpCredit_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlNoticeDataRp GetCreditControlNoticeData(GetCreditControlNoticeDataRt pRt) {
            GetCreditControlNoticeDataRp _rp = new GetCreditControlNoticeDataRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlNoticeData(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlLabelDisplay_ByAgentCodeInRp GetCreditControlLabelDisplay_ByAgentCodeIn(GetCreditControlLabelDisplay_ByAgentCodeInRt pRt) {
            GetCreditControlLabelDisplay_ByAgentCodeInRp _rp = new GetCreditControlLabelDisplay_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlLabelDisplay_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlRollingChartRp GetCreditControlRollingChart(GetCreditControlRollingChartRt pRt) {
            GetCreditControlRollingChartRp _rp = new GetCreditControlRollingChartRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlRollingChart(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAppointmentAnalysisRp GetCreditControlAppointmentAnalysis(GetCreditControlAppointmentAnalysisRt pRt) {
            GetCreditControlAppointmentAnalysisRp _rp = new GetCreditControlAppointmentAnalysisRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAppointmentAnalysis(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCreditControlAppointmentAnalysisListRp GetCreditControlAppointmentAnalysisList(GetCreditControlAppointmentAnalysisListRt pRt) {
            GetCreditControlAppointmentAnalysisListRp _rp = new GetCreditControlAppointmentAnalysisListRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAppointmentAnalysisList(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCreditControlContactChartRp GetCreditControlContactChart(GetCreditControlContactChartRt pRt) {
            GetCreditControlContactChartRp _rp = new GetCreditControlContactChartRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlContactChart(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlContactNoContactLstRp GetCreditControlContactNoContactLst(GetCreditControlContactNoContactLstRt pRt) {
            GetCreditControlContactNoContactLstRp _rp = new GetCreditControlContactNoContactLstRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlContactNoContactLst(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCurrListByDateRp GetCurrListByDate() {
            GetCurrListByDateRp _rp = new GetCurrListByDateRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCurrListByDate(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerSumRp GetCreditControlMarkerSum() {
            GetCreditControlMarkerSumRp _rp = new GetCreditControlMarkerSumRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerSum(ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerAnalysisRp GetCreditControlMarkerAnalysis(GetCreditControlMarkerAnalysisRt pRt) {
            GetCreditControlMarkerAnalysisRp _rp = new GetCreditControlMarkerAnalysisRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerAnalysis(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMarkerAnalysisChartRp GetCreditControlMarkerAnalysisChart(GetCreditControlMarkerAnalysisChartRt pRt) {
            GetCreditControlMarkerAnalysisChartRp _rp = new GetCreditControlMarkerAnalysisChartRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMarkerAnalysisChart(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_MthInterestByCompRp GetCreditControl_MthInterestByComp(GetCreditControl_MthInterestByCompRt pRt) {
            GetCreditControl_MthInterestByCompRp _rp = new GetCreditControl_MthInterestByCompRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_MthInterestByComp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControl_AgentSummaryRp GetCreditControl_AgentSummary(GetCreditControl_AgentSummaryRt pRt) {
            GetCreditControl_AgentSummaryRp _rp = new GetCreditControl_AgentSummaryRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControl_AgentSummary(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlCapitalRp GetCreditControlCapital(GetCreditControlCapitalRt pRt) {
            GetCreditControlCapitalRp _rp = new GetCreditControlCapitalRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlCapital(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCapitalTranDtl_ByCompRp GetCapitalTranDtl_ByComp(GetCapitalTranDtl_ByCompRt pRt) {
            GetCapitalTranDtl_ByCompRp _rp = new GetCapitalTranDtl_ByCompRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCapitalTranDtl_ByComp(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetCreditControlOverCreditMarkerRp GetCreditControlOverCreditMarker(GetCreditControlOverCreditMarkerRt pRt) {
            GetCreditControlOverCreditMarkerRp _rp = new GetCreditControlOverCreditMarkerRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlOverCreditMarker(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlMaxCreditMarkerRp GetCreditControlMaxCreditMarker(GetCreditControlMaxCreditMarkerRt pRt) {
            GetCreditControlMaxCreditMarkerRp _rp = new GetCreditControlMaxCreditMarkerRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlMaxCreditMarker(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentCredit_AgentCodeInRp GetAgentCredit_AgentCodeIn(GetAgentCredit_AgentCodeInRt pRt) {
            GetAgentCredit_AgentCodeInRp _rp = new GetAgentCredit_AgentCodeInRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetAgentCredit_AgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        //Set
        public SetCreditControlContactRp SetCreditControlContact(SetCreditControlContactRt pRt) {
            SetCreditControlContactRp _rp = new SetCreditControlContactRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlContact(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCreditControlDocRp SetCreditControlDoc(RollsMary.Data.RequestModels.SetCreditControlDocRt pRt) {
            SetCreditControlDocRp _rp = new SetCreditControlDocRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlDoc(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                FileServerHelper fileServerHelper = new FileServerHelper();
                for (int i = 0; i < pRt.pDocumentModel.Count; i++) {
                    fileServerHelper.WriteFileToFileServer(pRt.pDocumentModel[0].wCategory, pRt.pDocumentModel[0].wRefRID.ToString(), pRt.pDocumentModel[0].wType,
                        (long)_rp.wLst[0].RowID, pRt.pDocumentModel[0].wDocExt, pRt.pByteFile);
                }
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCreditControlBookmarkRp SetCreditControlBookmark(SetCreditControlBookmarkRt pRt) {
            SetCreditControlBookmarkRp _rp = new SetCreditControlBookmarkRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlBookmark(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCreditControlAssessRp SetCreditControlAssess(SetCreditControlAssessRt pRt) {
            SetCreditControlAssessRp _rp = new SetCreditControlAssessRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlAssess(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCreditControlNoticeRp SetCreditControlNotice(SetCreditControlNoticeRt pRt) {
            SetCreditControlNoticeRp _rp = new SetCreditControlNoticeRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlNotice(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCreditControlPenaltyProblemRp SetCreditControlPenaltyProblem(SetCreditControlPenaltyProblemRt pRt) {
            SetCreditControlPenaltyProblemRp _rp = new SetCreditControlPenaltyProblemRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlPenaltyProblem(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetCreditControlTmpCreditRp SetCreditControlTmpCredit(SetCreditControlTmpCreditRt pRt) {
            SetCreditControlTmpCreditRp _rp = new SetCreditControlTmpCreditRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlTmpCredit(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentListByFilterSetRp GetCreditControlAgentListByFilterSet(GetCreditControlAgentListByFilterSetRt pRt) {
            GetCreditControlAgentListByFilterSetRp _rp = new GetCreditControlAgentListByFilterSetRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentListByFilterSet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlFilterSetRp GetCreditControlFilterSet(GetCreditControlFilterSetRt pRt) {
            GetCreditControlFilterSetRp _rp = new GetCreditControlFilterSetRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlFilterSet(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlCreditSumRp GetCreditControlCreditSum(GetCreditControlCreditSumRt pRt) {
            GetCreditControlCreditSumRp _rp = new GetCreditControlCreditSumRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlCreditSum(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentCapitalRp GetAgentCapital(GetAgentCapitalRt pRt) {
            GetAgentCapitalRp _rp = new GetAgentCapitalRp();
            string _msg = string.Empty;
            try {
                CreditControlInfo _info = new CreditControlInfo();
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

        public GetAgentSummary_MthInterestByCompRp GetAgentSummary_MthInterestByComp(GetAgentSummary_MthInterestByCompRt pRt) {
            GetAgentSummary_MthInterestByCompRp _rp = new GetAgentSummary_MthInterestByCompRp();
            string _msg = string.Empty;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetAgentSummary_MthInterestByComp(pRt, ref _msg);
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
                CreditControlInfo _info = new CreditControlInfo();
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

        public GetAgentFollowGroupDetailRp GetAgentFollowGroupDetail(RollsMary.Data.RequestModels.GetByAgentCodeIn pRt) {
            GetAgentFollowGroupDetailRp _rp = new GetAgentFollowGroupDetailRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetAgentFollowGroupDetail(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = new List<GetAgentFollowGroupDetail_CreditControlResult>();
            }

            return _rp;
        }

        public GetAgentSummary_BAmountByCurrCodeRp GetAgentSummary_BAmountByCurrCode(GetAgentSummary_BAmountByCurrCodeRt pRt) {
            GetAgentSummary_BAmountByCurrCodeRp _rp = new GetAgentSummary_BAmountByCurrCodeRp();
            string _msg = string.Empty;
            try {
                CreditControlInfo _info = new CreditControlInfo();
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
                CreditControlInfo _info = new CreditControlInfo();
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
        public GetTeamMemberList_CreditControlRp GetTeamMemberList_CreditControl(GetTeamMemberList_CreditControlRt pRt) {
            GetTeamMemberList_CreditControlRp _rp = new GetTeamMemberList_CreditControlRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetTeamMemberList_CreditControl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentSummary_CapitalTran_DtlRp GetAgentSummary_CapitalTran_Dtl(GetAgentSummary_CapitalTran_DtlRt pRt) {
            GetAgentSummary_CapitalTran_DtlRp _rp = new GetAgentSummary_CapitalTran_DtlRp();
            string _msg = string.Empty;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetAgentSummary_CapitalTran_Dtl(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public GetDocumentByRefRidRp GetDocumentByRefRid(GetDocumentByRefRidRt pRt) {
            GetDocumentByRefRidRp _rp = new GetDocumentByRefRidRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetDocumentByRefRid(pRt);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAppointmentRp GetCreditControlAppointment(GetCreditControlAppointmentRt pRt) {
            GetCreditControlAppointmentRp _rp = new GetCreditControlAppointmentRp();
            string _msg = string.Empty;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAppointment(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
                AcsUtils.WriteEvtLog(SysMsgType.ERROR.ToString(), _ex);
            }
            return _rp;
        }

        public SetCreditControlAppointmentRp SetCreditControlAppointment(SetCreditControlAppointmentRt pRt) {
            SetCreditControlAppointmentRp _rp = new SetCreditControlAppointmentRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetCreditControlAppointment(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAppointment_ByRowIDRp GetCreditControlAppointment_ByRowID(GetByRowIdRt pRt) {
            GetCreditControlAppointment_ByRowIDRp _rp = new GetCreditControlAppointment_ByRowIDRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAppointment_ByRowID(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetLyncsonReportRp GetLyncsonReport(Data.RequestModels.CreditControl.GetLyncsonReportRt pRt) {
            GetLyncsonReportRp _rp = new GetLyncsonReportRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetLyncsonReport(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }


        public GetLyncsonReportLstRp GetLyncsonReportLst(GetLyncsonReportLstRt pRt) {
            GetLyncsonReportLstRp _rp = new GetLyncsonReportLstRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetLyncsonReportLst(pRt, ref _msg);
                _rp.wRecordCount = 1;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public SetLyncsonReportRp SetLyncsonReport(SetLyncsonReportRt pRt) {
            SetLyncsonReportRp _rp = new SetLyncsonReportRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.SetLyncsonReport(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public ActionLyncsonReportRp ActionLyncsonReport(ActionLyncsonReportRt pRt) {
            ActionLyncsonReportRp _rp = new ActionLyncsonReportRp();
            string _msg = String.Empty;
            int? _ErrCode = 0;
            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.ActionLyncsonReport(pRt, ref _ErrCode, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.ErrCode = _ErrCode;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetBFTranOutstanding_ByAgentCodeInRp GetBFTranOutstanding_ByAgentCodeIn(GetBFTranOutstanding_ByAgentCodeInRt pRt) {
            GetBFTranOutstanding_ByAgentCodeInRp _rp = new GetBFTranOutstanding_ByAgentCodeInRp();
            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetBFTranOutstanding_ByAgentCodeIn(pRt, ref _msg);
                _rp.wRecordCount = _rp.wLst.Count;
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentFollowRp GetAgentFollow(GetAgentFollowRt pRt) {
            GetAgentFollowRp _rp = new GetAgentFollowRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetAgentFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
        public GetCreditControlAgentFollowRp GetCreditControlAgentFollow(GetCreditControlAgentFollowRt pRt) {
            GetCreditControlAgentFollowRp _rp = new GetCreditControlAgentFollowRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentFollow(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetCreditControlAgentFollowDtl_ByAgentCodeInRp GetCreditControlAgentFollowDtl_ByAgentCodeIn(GetCreditControlAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetCreditControlAgentFollowDtl_ByAgentCodeInRp _rp = new GetCreditControlAgentFollowDtl_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetCreditControlAgentFollowDtl_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }

        public GetAgentFollowDtl_ByAgentCodeInRp GetAgentFollowDtl_ByAgentCodeIn(GetAgentFollowDtl_ByAgentCodeInRt pRt) {
            GetAgentFollowDtl_ByAgentCodeInRp _rp = new GetAgentFollowDtl_ByAgentCodeInRp();

            string _msg = String.Empty;

            try {
                CreditControlInfo _info = new CreditControlInfo();
                _rp.wLst = _info.GetAgentFollowDtl_ByAgentCodeIn(pRt, ref _msg);
                _rp.msg = string.IsNullOrEmpty(_msg) ? "OK" : _msg;
                _rp.wRecordCount = _rp.wLst.Count();
            } catch (Exception _ex) {
                _rp.msg = (_ex.Message ?? "") + (_msg ?? "");
                _rp.wLst = null;
            }

            return _rp;
        }
    }
}
