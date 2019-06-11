//using RollsMary.Data.DataContext.WebApiContext;
//using RollsMary.Data.Infos.WebApi;
//using RollsMary.Data.RequestModels.WebApi;
using RollsMary.WebAPI.CRMDB.DataContext;
using RollsMary.WebAPI.CRMDB.Models;
using RollsMary.WebAPI.CRMDB.Service;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.Http;

namespace RollsMary.WebAPI.CRMDB.Controllers.V1 {

    public class ApiCRMDBController : ApiController {
        CrmDBWebApiInfo _webApiInfo = new CrmDBWebApiInfo();
        private string __errMsg = string.Empty;

        [HttpPost]
        public string GetVersion() {
            return "v1";
        }

        // 1.0 Get Agent Information
        [HttpPost]
        public CRMDB_GetAgentInfo GetAgentInfo(CRMDB_GetAgentInfoRt _rp) {
            CRMDB_GetAgentInfo _rtn = new CRMDB_GetAgentInfo();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        CRMDB_GetAgentInfoResult _rec = _webApiInfo.CRMDB_GetAgentInfo(_rp, ref __errMsg).FirstOrDefault();
                        _rtn.AgentCodeDisplay = _rec.wAgentCodeDisplay;
                        _rtn.AgentCode = _rec.wAgentCode;
                        _rtn.AgentCode_Old = _rec.wAgentCode_Old;
                        _rtn.AgentName = _rec.wAgentCName;
                        _rtn.AgentNickName = _rec.wAgentNickName;
                        _rtn.AgentCreateDate = _rec.wCreateDate;
                        _rtn.AgentBirthDate = _rec.wBirthDate;
                        _rtn.AgentSpoken = _rec.wSpokenLang;
                        _rtn.UpAgentCodeDisplay = _rec.wUpLvlAgentCodeDisplay;
                        _rtn.AccountIdentity = _rec.wAccountIdentity;
                        _rtn.AccountLevel = _rec.wAccountType;
                        _rtn.AccountTypePlayerRatio = _rec.wAccountTypePlayerRatio;
                        _rtn.AccountTypeAgentRatio = _rec.wAccountTypeAgentRatio;
                        _rtn.AccountRepresentativeMDGroup = _rec.wAccountRepMDGroup;
                        _rtn.AccountRepresentativeMDAssistant = _rec.wAccountRepMDAssistant;
                        _rtn.AccountRepresentativeMDTel = _rec.wAccountRepMDTel;
                        _rtn.AccountRepresentativeBDGroup = _rec.wAccountRepBDGroup;
                        _rtn.AccountRepresentativeBDAssistant = _rec.wAccountRepBDAssistant;
                        _rtn.AccountRepresentativeBDTel = _rec.wAccountRepBDTel;
                        _rtn.IsHighDeposit = _rec.wIsHighDeposit;
                        _rtn.IsMonthInterest = _rec.wIsMthInterest;
                        _rtn.IsBlacklisted = _rec.wIsBlacklisted;
                        _rtn.IsIOUTerminate = _rec.wIsIOUTerminate;
                        _rtn.IsMDStar = _rec.wIsMDStar;
                        _rtn.AgentType = _rec.wAgentType;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 2.0 Get Agent Related Account
        [HttpPost]
        public CRMDB_GetAgentRelatedAccountLst GetAgentRelatedAccount(CRMDB_GetAgentRelatedAccountRt _rp) {
            CRMDB_GetAgentRelatedAccountLst _rtn = new CRMDB_GetAgentRelatedAccountLst();
            List<CRMDB_GetAgentRelatedAccount> _list = new List<CRMDB_GetAgentRelatedAccount>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentRelatedAccountResult> _resultLst = _webApiInfo.CRMDB_GetAgentRelatedAccount(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentRelatedAccountResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentRelatedAccount() {
                                    AccountRole = _m.wAccountRole,
                                    AgentCodeDisplay = _m.wAgentCodeDisplay,
                                    AccountIdentity = _m.wAccountIdentity,
                                    AccountLevel = _m.wAccountLevel,
                                    AccountTypeAgentRatio = _m.wAccountTypeAgentRatio,
                                    AccountTypePlayerRatio = _m.wAccountTypePlayerRatio,
                                    AgentType = _m.wAgentType
                                });
                            }
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 3.0 Get Agent Tree View
        [HttpPost]
        public CRMDB_GetAgentTreeViewLst GetAgentTreeView(CRMDB_GetAgentTreeViewRt _rp) {
            CRMDB_GetAgentTreeViewLst _rtn = new CRMDB_GetAgentTreeViewLst();
            List<CRMDB_GetAgentTreeView> _list = new List<CRMDB_GetAgentTreeView>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentTreeViewResult> _resultLst = _webApiInfo.CRMDB_GetAgentTreeView(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentTreeViewResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentTreeView() {
                                    Level = _m.wLevel,
                                    AgentCodeDisplay = _m.wAgentCodeDisplay,
                                    AgentName = _m.wAgentName,
                                    AccountIdentity = _m.wAccountIdentity,
                                    AccountLevel = _m.wAccountLevel,
                                    AgentTiers = _m.wAgentTiers,
                                    AccountTypeAgentRatio = _m.wAccountTypeAgentRatio,
                                    AccountTypePlayerRatio = _m.wAccountTypePlayerRatio
                                });
                            }
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 4.0 Get Agent HS Check In
        [HttpPost]
        public CRMDB_GetAgentHSCheckInLst GetAgentHSCheckIn(CRMDB_GetAgentHSCheckInRt _rp) {
            CRMDB_GetAgentHSCheckInLst _rtn = new CRMDB_GetAgentHSCheckInLst();
            List<CRMDB_GetAgentHSCheckIn> _list = new List<CRMDB_GetAgentHSCheckIn>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    } else if (_rp.Period == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Period;";
                        _isValid = false;
                    } else if (_rp.NumberOfMonths <= 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: NumberOfMonths;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentHSCheckInResult> _resultLst = _webApiInfo.CRMDB_GetAgentHSCheckIn(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentHSCheckInResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentHSCheckIn() {
                                    Period = _m.wYearMth,
                                    CheckInTimes = _m.wCheckinTimes
                                });
                            }
                            _rtn.StatusDescription = _resultLst.FirstOrDefault().wStatusDescription;
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 5.0 Get Agent HS Rolling
        [HttpPost]
        public CRMDB_GetAgentHSRollingLst GetAgentHSRolling(CRMDB_GetAgentHSRollingRt _rp) {
            CRMDB_GetAgentHSRollingLst _rtn = new CRMDB_GetAgentHSRollingLst();
            List<CRMDB_GetAgentHSRolling> _list = new List<CRMDB_GetAgentHSRolling>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    } else if (_rp.Period == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Period;";
                        _isValid = false;
                    } else if (_rp.NumberOfMonths <= 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: NumberOfMonths;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentHSRollingResult> _resultLst = _webApiInfo.CRMDB_GetAgentHSRolling(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentHSRollingResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentHSRolling() {
                                    Period = _m.wYearMth,
                                    RollingHKD = _m.wRollingHKD
                                });
                            }
                            _rtn.AverageMonthlyRollingHKD = _resultLst.FirstOrDefault().wAverageMthRollHKD;
                        }

                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 6.0 Get Agent HS Expense
        [HttpPost]
        public CRMDB_GetAgentHSExpenseLst GetAgentHSExpense(CRMDB_GetAgentHSExpenseRt _rp) {
            CRMDB_GetAgentHSExpenseLst _rtn = new CRMDB_GetAgentHSExpenseLst();
            List<CRMDB_GetAgentHSExpense> _list = new List<CRMDB_GetAgentHSExpense>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    } else if (_rp.Period == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: Period;";
                        _isValid = false;
                    } else if (_rp.NumberOfMonths <= 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: NumberOfMonths;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentHSExpenseResult> _resultLst = _webApiInfo.CRMDB_GetAgentHSExpense(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentHSExpenseResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentHSExpense() {
                                    Type = _m.wType,
                                    AccumulateEatTimes = _m.wAccumulateEatTimes,
                                    AccumulateEatExpenseHKD = _m.wAccumulateEatExpenseHKD
                                });
                            }
                            _rtn.AverageMonthlyExpenseHKD = _resultLst.FirstOrDefault().wAverageMthExpHKD;
                            _rtn.NonSettleExpenseHKD = _resultLst.FirstOrDefault().wNonSettleExpenseHKD;
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 7.0 Get Agent Win Loss
        [HttpPost]
        public CRMDB_GetAgentHSWinLoss GetAgentHSWinLoss(CRMDB_GetAgentHSWinLossRt _rp) {
            CRMDB_GetAgentHSWinLoss _rtn = new CRMDB_GetAgentHSWinLoss();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        CRMDB_GetAgentHSWinLossResult _rec = _webApiInfo.CRMDB_GetAgentHSWinLoss(_rp, ref __errMsg).FirstOrDefault();
                        _rtn.AccoumulateWinLossRatio = _rec.wAccoumulateWinLossRatio;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 8.0 Get Agent Credit
        [HttpPost]
        public CRMDB_GetAgentHSCreditLst GetAgentHSCredit(CRMDB_GetAgentHSCreditRt _rp) {
            CRMDB_GetAgentHSCreditLst _rtn = new CRMDB_GetAgentHSCreditLst();
            List<CRMDB_GetAgentHSCredit> _list = new List<CRMDB_GetAgentHSCredit>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentHSCreditResult> _resultLst = _webApiInfo.CRMDB_GetAgentHSCredit(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentHSCreditResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentHSCredit() {
                                    Code = _m.wLabel,
                                    LabelDescription = _m.wLabelDescription,
                                    TextColor = _m.wTextColor,
                                    BGColor = _m.wBGColor
                                });
                            }
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }


        //  9.0 Get 對上 x 次的入場記錄
        [HttpPost]
        public AgentSummaryPlaceLst GetAgentInHouseSummary(CRMDB_GetAgentInHouseSummaryRt _rp) {
            AgentSummaryPlaceLst _rtn = new AgentSummaryPlaceLst();
            List<AgentSummaryPlace> _list = new List<AgentSummaryPlace>();

            bool _isValid = true;

            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                    if (_rp.LastCheckInTran <= 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: LastCheckInTran /Not Allow Less than equal to Zero Transaction;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        bool _firstOrDefault = false;
                        List<RollingCageTotalLst> _rollingCageTotal = new List<RollingCageTotalLst>();
                        List<CRMDB_GetAgentInHouseSummaryResult> _resultLst = _webApiInfo.CRMDB_GetAgentInHouseSummary(_rp, ref __errMsg);
                        if (_resultLst == null || _resultLst.Count() == 0 || _resultLst.Where(q => q.wCompNo > 0).Count() == 0) {
                            _rtn.wSuccess = true;
                            _rtn.wMsg += "Record Not Found";
                            return _rtn;
                        }
                        if (_firstOrDefault == false) {
                            _firstOrDefault = true;
                            _rtn.num_customer_in = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault().wCustomer_In ?? 0;
                            _rtn.num_customer_out = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault().wCustomer_Out ?? 0;
                            _rtn.num_customer_total = _resultLst.Where(q => q.wCompNo > 0).FirstOrDefault().wCustomer_Total ?? 0;
                        }

                        foreach (CRMDB_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo == 0 && q.RowID == 0)) {
                            _rollingCageTotal.Add(new RollingCageTotalLst() {
                                currency_code = _m.wCurrCode,
                                rolling = (decimal)_m.wRoll
                            });
                        }
                        _rtn.rolling_cage_total = _rollingCageTotal;

                        foreach (CRMDB_GetAgentInHouseSummaryResult _m in _resultLst.Where(q => q.wCompNo > 0 && q.wTranType == "")) {
                            List<CustWinLossRemarkLst> _remarklist = new List<CustWinLossRemarkLst>();
                            foreach (CRMDB_GetAgentInHouseSummaryResult _r in _resultLst.Where(q => q.wTranType == "D" && q.wRollTranNo == _m.wRollTranNo).OrderByDescending(q => q.wDateTime)) {
                                _remarklist.Add(new CustWinLossRemarkLst() {
                                    datetime = _r.wDateTime,
                                    type_TT = _r.wActionType_TT,
                                    type = _r.wActionType,
                                    remark = _r.wRemark
                                });
                            }
                            _list.Add(new AgentSummaryPlace() {
                                agent_code = _m.wAgentCode,
                                agent_codein = _m.wAgentCodeIn,
                                agent_name = _m.wAgentCName,
                                company_no_TT = _m.wCompNo_TT,
                                company_no = _m.wCompNo,
                                company_name = _m.wCompCName,
                                customer_name = _m.wCustCName,
                                currency_code_TT = _m.wCurrCode_TT,
                                currency_code = _m.wCurrCode,
                                currency_name = _m.wCurrCName,
                                win_loss = _m.wWinLoss,
                                rolling = _m.wRoll,
                                checkin_time = _m.wInDateTime,
                                exit_time = _m.wOutDateTime,
                                is_bplay = _m.wIsBPlay,
                                is_telebet = _m.wIsTelebet,
                                is_operate = _m.wIsOperate,
                                capital_remark = _remarklist,
                                customer_count = _m.wCustomerCount ?? 0
                            });
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;

        }

        // 10.0 上次接觸太陽城日期
        [HttpPost]
        public CRMDB_GetAgentLastTran GetAgentLastTran(CRMDB_GetAgentLastTranRt _rp) {
            CRMDB_GetAgentLastTran _rtn = new CRMDB_GetAgentLastTran();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentLastTranResult> _resultLst = _webApiInfo.CRMDB_GetAgentLastTran(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            CRMDB_GetAgentLastTranResult _m = _resultLst.FirstOrDefault();
                            _rtn.TranDesc = _m.wTranDesc;
                            _rtn.LastDateTime = _m.wDateTime;
                            _rtn.wSuccess = true;
                            _rtn.wMsg = "";
                        }

                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

        // 11.0 場館使用次數(所有場面check-in records, order by 最多次數)
        [HttpPost]
        public CRMDB_GetAgentCheckInByCageLst GetAgentCheckInByCage(CRMDB_GetAgentCheckInByCageRt _rp) {
            CRMDB_GetAgentCheckInByCageLst _rtn = new CRMDB_GetAgentCheckInByCageLst();
            List<CRMDB_GetAgentCheckInByCage> _list = new List<CRMDB_GetAgentCheckInByCage>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentCheckInByCageResult> _resultLst = _webApiInfo.CRMDB_GetAgentCheckInByCage(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentCheckInByCageResult _m in _resultLst) {
                                _list.Add(new CRMDB_GetAgentCheckInByCage() {
                                    CompNo = _m.wCompNo,
                                    CompanyName = _m.wCompanyName,
                                    NoOfCheckIn = _m.wNoOfCheckIn
                                });
                            }
                        }
                        _rtn.data = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }
        // 12.0 跟進組別


        [HttpPost]
        public CRMDB_GetAgentFollowLst GetAgentFollow(CRMDB_GetAgentFollowRt _rp) {
            CRMDB_GetAgentFollowLst _rtn = new CRMDB_GetAgentFollowLst();
            List<CRMDB_GetFollowTeam> _list = new List<CRMDB_GetFollowTeam>();
            bool _isValid = true;
            try {
                //checking parameters
                if (_rp != null) {
                    if (_rp.AgentCodeIn == null) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Missing parameter: AgentCodeIn;";
                        _isValid = false;
                    }
                } else if (_rp == null) {
                    _rtn.wSuccess = false;
                    _rtn.wMsg += "Missing All parameters;";
                    _isValid = false;
                }
                if (_isValid) {
                    List<GetAgentByCodeInResult> _agentInfo = _webApiInfo.GetAgentByCodeIn(_rp.AgentCodeIn);
                    if (_agentInfo.Count == 0) {
                        _rtn.wSuccess = false;
                        _rtn.wMsg += "Agent Not Found;";
                        _isValid = false;
                    } else {
                        List<CRMDB_GetAgentFollowResult> _resultLst = _webApiInfo.CRMDB_GetAgentFollow(_rp, ref __errMsg);
                        if (_resultLst != null && _resultLst.Count > 0) {
                            foreach (CRMDB_GetAgentFollowResult _m in _resultLst.Where(q => q.wType == "H").ToList()) {
                                long? _key = _m.wRid;
                                List<CRMDB_GetFollowTeamMember> _sublist = new List<CRMDB_GetFollowTeamMember>();
                                foreach (CRMDB_GetAgentFollowResult _dtl in _resultLst.Where(q => q.wType == "D" && q.wRid == _key).ToList()) {
                                    _sublist.Add(new CRMDB_GetFollowTeamMember() {
                                        MemberName = _dtl.wStaffName,
                                        Status = _dtl.wStaffFollowStatus
                                    });
                                }
                                _list.Add(new CRMDB_GetFollowTeam() {
                                    TeamName = _m.wTeamName,
                                    DepartmentName = _m.wDepartmentName,
                                    DataSet_Member = _sublist
                                });
                            }
                        }
                        _rtn.DataSet_Team = _list;
                        _rtn.wSuccess = true;
                        _rtn.wMsg = "";
                    }
                }

            } catch (Exception ex) {
                _rtn.ThrowException(ex);
            }
            return _rtn;
        }

    }
}
