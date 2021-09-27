using CRM.Other.OtherService;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using System;
using System.Threading.Tasks;

namespace CRM.Other.Service {
    public class OtherRepository : IOtherRepository {

        private OtherServiceClient CreateClient() {
            //WSHttpBinding _certBaseBinding = ConnectionSet.CertBaseBinding;
            //_certBaseBinding.Security.Message.ClientCredentialType = MessageCredentialType.Certificate;
            //_certBaseBinding.Security.Message.EstablishSecurityContext = false;
            CustomHttpBinding _certBaseBinding = new CustomHttpBinding(SysInfo.USE_HTTPS);
            OtherServiceClient _client = new OtherServiceClient(_certBaseBinding, ConnectionSet.CRM_OtherEndpointAddress);
            //Acs.Gz.ServiceModel.Proxy<OtherService.IOtherService>.Configure(_client);
            //OtherServiceClient _client = new OtherServiceClient(SysInfo.WCF_BINDING);
            RollsMary.Share.Utils.ConfigureCustomBinding<IOtherService>(_client);
            return _client;
        }

        #region 投訴管理
        public GetComplaintRp GetComplaint(GetComplaintRt GetComplaintRt) {
            GetComplaintRp _rtn = new GetComplaintRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetComplaint(GetComplaintRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetComplaintLstRp> GetComplaintLstAsync(GetComplaintLstRt GetComplaintLstRt) {
            GetComplaintLstRp _rtn = new GetComplaintLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetComplaintLstAsync(GetComplaintLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetComplaintFollowRp> GetComplaintFollowAsync(GetComplaintFollowRt GetComplaintFollowRt) {
            GetComplaintFollowRp _rtn = new GetComplaintFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetComplaintFollowAsync(GetComplaintFollowRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetComplaintFollowLstRp> GetComplaintFollowLstAsync(GetComplaintFollowLstRt GetComplaintFollowLstRt) {
            GetComplaintFollowLstRp _rtn = new GetComplaintFollowLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetComplaintFollowLstAsync(GetComplaintFollowLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public async Task<GetComplaintUserLstRp> GetComplaintUserLstAsync(GetComplaintUserLstRt GetComplaintUserLstRt) {
            GetComplaintUserLstRp _rtn = new GetComplaintUserLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetComplaintUserLstAsync(GetComplaintUserLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetComplaintRp SetComplaint(SetComplaintRt pRt, ActionType pType) {
            SetComplaintRp _rtn = new SetComplaintRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetComplaint(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public SetComplaintFollowRp SetComplaintFollow(SetComplaintFollowRt pRt, ActionType pType) {
            SetComplaintFollowRp _rtn = new SetComplaintFollowRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetComplaintFollow(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region 集團意見及需求管理
        public async Task<GetAdviceLstRp> GetAdviceLstAsync(GetAdviceLstRt GetAdviceLstRt) {
            GetAdviceLstRp _rtn = new GetAdviceLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAdviceLstAsync(GetAdviceLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetAdviceRp> GetAdviceAsync(GetAdviceRt GetAdviceRt) {
            GetAdviceRp _rtn = new GetAdviceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetAdviceAsync(GetAdviceRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetAdviceRp SetAdvice(SetAdviceRt pRt, ActionType pType) {
            SetAdviceRp _rtn = new SetAdviceRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetAdvice(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRptAdviceRp GetRptAdvice(GetRptAdviceRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetRptAdvice(pRt);
            }
        }

        //public SetAdviceFollowRp SetAdviceFollow(SetAdviceFollowRt pRt) {
        //    using (var _client = CreateClient()) {
        //        return _client.SetAdviceFollow(pRt);
        //    }
        //}

        //public GetAdviceFollowRp GetAdviceFollow(GetAdviceFollowRt pRt) {
        //    using (var _client = CreateClient()) {
        //        return _client.GetAdviceFollow(pRt);
        //    }
        //}

        //public GetAdviceFollowLstRp GetAdviceFollowLst(GetAdviceFollowLstRt pRt) {
        //    using (var _client = CreateClient()) {
        //        return _client.GetAdviceFollowLst(pRt);
        //    }
        //}
        #endregion

        #region 積分買賣管理
        public async Task<GetPointsTradingLstRp> GetPointsTradingLstAsync(GetPointsTradingLstRt GetPointsTradingLstRt) {
            GetPointsTradingLstRp _rtn = new GetPointsTradingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPointsTradingLstAsync(GetPointsTradingLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPointsTradingLstRp GetPointsTradingLst(GetPointsTradingLstRt GetPointsTradingLstRt) {
            GetPointsTradingLstRp _rtn = new GetPointsTradingLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPointsTradingLst(GetPointsTradingLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPointsTradingRp> GetPointsTradingAsync(GetPointsTradingRt GetPointsTradingRt) {
            GetPointsTradingRp _rtn = new GetPointsTradingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPointsTradingAsync(GetPointsTradingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPointsTradingRp GetPointsTrading(GetPointsTradingRt GetPointsTradingRt) {
            GetPointsTradingRp _rtn = new GetPointsTradingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPointsTrading(GetPointsTradingRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetPointsTradingRp SetPointsTrading(SetPointsTradingRt pRt, ActionType pType) {
            SetPointsTradingRp _rtn = new SetPointsTradingRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPointsTrading(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPointsTradingRemarksRp> GetPointsTradingRemarksAsync(GetPointsTradingRemarksRt GetPointsTradingRemarksRt) {
            GetPointsTradingRemarksRp _rtn = new GetPointsTradingRemarksRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPointsTradingRemarksAsync(GetPointsTradingRemarksRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        public GetPointsTradingRemarksRp GetPointsTradingRemarks(GetPointsTradingRemarksRt GetPointsTradingRemarksRt) {
            GetPointsTradingRemarksRp _rtn = new GetPointsTradingRemarksRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPointsTradingRemarks(GetPointsTradingRemarksRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPointsTradingRemarksLstRp> GetPointsTradingRemarksLstAsync(GetPointsTradingRemarksLstRt GetPointsTradingRemarksLstRt) {
            GetPointsTradingRemarksLstRp _rtn = new GetPointsTradingRemarksLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPointsTradingRemarksLstAsync(GetPointsTradingRemarksLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPointsTradingRemarksLstRp GetPointsTradingRemarksLst(GetPointsTradingRemarksLstRt GetPointsTradingRemarksLstRt) {
            GetPointsTradingRemarksLstRp _rtn = new GetPointsTradingRemarksLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPointsTradingRemarksLst(GetPointsTradingRemarksLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPointsTradingHistoryRp> GetPointsTradingHistoryAsync(GetPointsTradingHistoryRt GetPointsTradingHistoryRt) {
            GetPointsTradingHistoryRp _rtn = new GetPointsTradingHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPointsTradingHistoryAsync(GetPointsTradingHistoryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPointsTradingHistoryRp GetPointsTradingHistory(GetPointsTradingHistoryRt GetPointsTradingHistoryRt) {
            GetPointsTradingHistoryRp _rtn = new GetPointsTradingHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPointsTradingHistory(GetPointsTradingHistoryRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public async Task<GetPointsTradingHistoryLstRp> GetPointsTradingHistoryLstAsync(GetPointsTradingHistoryLstRt GetPointsTradingHistoryLstRt) {
            GetPointsTradingHistoryLstRp _rtn = new GetPointsTradingHistoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = await _client.GetPointsTradingHistoryLstAsync(GetPointsTradingHistoryLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetPointsTradingHistoryLstRp GetPointsTradingHistoryLst(GetPointsTradingHistoryLstRt GetPointsTradingHistoryLstRt) {
            GetPointsTradingHistoryLstRp _rtn = new GetPointsTradingHistoryLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetPointsTradingHistoryLst(GetPointsTradingHistoryLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetPointsTradingRemarksRp SetPointsTradingRemarks(SetPointsTradingRemarksRt pRt, ActionType pType) {
            SetPointsTradingRemarksRp _rtn = new SetPointsTradingRemarksRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPointsTradingRemarks(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public SetPointsTradingHistoryRp SetPointsTradingHistory(SetPointsTradingHistoryRt pRt, ActionType pType) {
            SetPointsTradingHistoryRp _rtn = new SetPointsTradingHistoryRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.SetPointsTradingHistory(pRt, pType);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRptPointsTradingRp GetRptPointsTrading(GetRptPointsTradingRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetRptPointsTrading(pRt);
            }
        }

        #endregion

        #region Process List
        public GetProcessLstRp GetProcessLst(GetProcessLstRt GetProcessLstRt) {
            GetProcessLstRp _rtn = new GetProcessLstRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetProcessLst(GetProcessLstRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }
        #endregion

        #region Complaint
        public GetCompByUserRp GetCompByUser(GetCompByUserRt pGetCompByUserRt) {
            GetCompByUserRp _rtn = new GetCompByUserRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCompByUser(pGetCompByUserRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetCompByUserRidRp GetCompByUserRid(GetCompByUserRidRt pGetCompByUserRidRt) {
            GetCompByUserRidRp _rtn = new GetCompByUserRidRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetCompByUserRid(pGetCompByUserRidRt);
                } catch (Exception ex) {
                    throw ex;
                }
            }
            return _rtn;
        }

        public GetRptComplaintRp GetRptComplaint(GetRptComplaintRt pRt) {
            using (var _client = CreateClient()) {
                return _client.GetRptComplaint(pRt);
            }
        }
        #endregion

        #region Agent Auth List
        public GetAgentAuthList_ByAgentCodeRp GetAgentAuthList_ByAgentCode(GetAgentAuthList_ByAgentCodeRt pRt) {
            GetAgentAuthList_ByAgentCodeRp _rtn = new GetAgentAuthList_ByAgentCodeRp();
            using (var _client = CreateClient()) {
                try {
                    _rtn = _client.GetAgentAuthList_ByAgentCode(pRt);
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
    }
}
