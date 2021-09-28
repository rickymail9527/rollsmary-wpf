using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel.Popup {
    public class PopupAgentRelatedOutstandingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentRelatedOutstandingViewModel>(TypeKey);
        }

        private IBaseRepository __repository;
        private GetAgentRelatedOutstandingRt _paramInRt;

        public PopupAgentRelatedOutstandingViewModel(IBaseRepository pRepository) { __repository = pRepository; }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING;
            ModuleTitle = Lang.typeAGENTRELATEDOUTSTANDING_Core;
            TitleName = Lang.typeAGENTRELATEDOUTSTANDING_Core;

            Set_CommandEnable(CommandLst.SearchCommand, false);

            base.Set_ViewModel();
        }

        public override void Preload() {
            _paramInRt = new GetAgentRelatedOutstandingRt();

            _ParamInCustPitData = null;

            _paramInRt.pRefNo = ParamIn.bRefNo;
            _paramInRt.pAgentCodeIn = ParamIn.bAgentCodeIn ?? string.Empty;
            _paramInRt.pCustomerRid = ParamIn.bRowID;

            if (ParamIn.bData != null) {
                if (ParamIn.bData is RecentPitTranDataModel) {
                    _ParamInCustPitData = ParamIn.bData as RecentPitTranDataModel;
                }
            } else {
                RecentPitTranDataModel _pitCustModel = new RecentPitTranDataModel();
                _pitCustModel.CustomerRID = ParamIn.bRowID;
                _pitCustModel.CustType = "PITCUST";

                _ParamInCustPitData = _pitCustModel;
            }

            LoadData();
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();

            base.Run_SearchCommand();
        }

        public override void Run_CloseCommand() {

            ParamOut = new ModelBase() { bData = LogData, bPageActionType = ParamIn.bPageActionType };

            base.Run_CloseCommand(PopupResultType.Success);
        }
        #region Command

        #endregion

        #region Data Binding
        private DateTime __CurrDateTime;
        public DateTime CurrDateTime {
            get { return __CurrDateTime; }
            set { Set(() => CurrDateTime, ref __CurrDateTime, value); }
        }

        private string __RelatedAgent = string.Empty;
        public string RelatedAgent {
            get { return __RelatedAgent; }
            set { Set(() => RelatedAgent, ref __RelatedAgent, value); }
        }

        private string __RelatedRule = string.Empty;
        public string RelatedRule {
            get { return __RelatedRule; }
            set { Set(() => RelatedRule, ref __RelatedRule, value); }
        }

        private string __RelatedName = string.Empty;
        public string RelatedName {
            get { return __RelatedName; }
            set { Set(() => RelatedName, ref __RelatedName, value); }
        }

        private AgentRelatedOutstandingLogModel __LogData = new AgentRelatedOutstandingLogModel();
        public AgentRelatedOutstandingLogModel LogData {
            get { return __LogData; }
            set { Set(() => LogData, ref __LogData, value); }
        }

        private DataList<GetAgentRelatedOutstandingResult> __AgentRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>();
        public DataList<GetAgentRelatedOutstandingResult> AgentRelatedOutstandingData {
            get { return __AgentRelatedOutstandingData; }
            set { Set(() => AgentRelatedOutstandingData, ref __AgentRelatedOutstandingData, value); }
        }

        private DataList<GetAgentRelatedOutstandingResult> __AgentCustRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>();
        public DataList<GetAgentRelatedOutstandingResult> AgentCustRelatedOutstandingData {
            get { return __AgentCustRelatedOutstandingData; }
            set { Set(() => AgentCustRelatedOutstandingData, ref __AgentCustRelatedOutstandingData, value); }
        }

        private PopupAgentRelatedOutstandingItemViewModel _RelatedAgentVM;
        public PopupAgentRelatedOutstandingItemViewModel RelatedAgentVM {
            get {
                if (_RelatedAgentVM == null) {
                    _RelatedAgentVM = new PopupAgentRelatedOutstandingItemViewModel();
                }
                return _RelatedAgentVM;
            }
        }

        private PopupAgentRelatedOutstandingItemViewModel _RelatedAgentCustVM;
        public PopupAgentRelatedOutstandingItemViewModel RelatedAgentCustVM {
            get {
                if (_RelatedAgentCustVM == null) {
                    _RelatedAgentCustVM = new PopupAgentRelatedOutstandingItemViewModel();
                }
                return _RelatedAgentCustVM;
            }
        }

        private PopupAgentRelatedOutstandingItemViewModel _RelatedCustPitDataVM;
        public PopupAgentRelatedOutstandingItemViewModel RelatedCustPitDataVM {
            get {
                if (_RelatedCustPitDataVM == null) {
                    _RelatedCustPitDataVM = new PopupAgentRelatedOutstandingItemViewModel();
                }
                return _RelatedCustPitDataVM;
            }
        }

        private RecentPitTranDataModel _ParamInCustPitData;
        public RecentPitTranDataModel ParamInCustPitData {
            get {
                if (_ParamInCustPitData == null) {
                    _ParamInCustPitData = new RecentPitTranDataModel();
                }
                return _ParamInCustPitData;
            }
        }

        private ObservableCollection<Model.AgentRelatedOutstandingItemModel> _OutstandingAgentItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();
        public ObservableCollection<Model.AgentRelatedOutstandingItemModel> OutstandingAgentItemList {
            get { return _OutstandingAgentItemList; }
            set { Set(() => OutstandingAgentItemList, ref _OutstandingAgentItemList, value); }
        }

        private ObservableCollection<Model.AgentRelatedOutstandingItemModel> _OutstandingAgentCustItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();
        public ObservableCollection<Model.AgentRelatedOutstandingItemModel> OutstandingAgentCustItemList {
            get { return _OutstandingAgentCustItemList; }
            set { Set(() => OutstandingAgentCustItemList, ref _OutstandingAgentCustItemList, value); }
        }
        #endregion

        #region Function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetAgentRelatedOutstandingRp _u = await __repository.GetAgentRelatedOutstandingAsync(_paramInRt);
                LogData.GetAgentRelatedOutstandingData = _u;

                RelatedName = "";
                RelatedRule = "";

                CurrDateTime = DateTime.Now;

                if (_u.wRecordCount > 0) {
                    AgentRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>(_u.wLst.Where(x => x.wRecCategory == "RELATED_AGENT"));
                    AgentCustRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>(_u.wLst.Where(x => new string[] { "CUST_RELATED_AGENT", "RELATED_AGENT_CUST" }.Contains( x.wRecCategory)));

                    if (AgentRelatedOutstandingData.Count > 0) {
                        await SetTopBarData(AgentRelatedOutstandingData);
                        await SetRelatedAgentData(AgentRelatedOutstandingData);
                    }
                    if (AgentCustRelatedOutstandingData.Count > 0) {
                        await SetRelatedAgentCustData(AgentCustRelatedOutstandingData);                        
                    }
                    await SetRelatedCustPitData(AgentCustRelatedOutstandingData, _ParamInCustPitData);
                } else {
                    AgentRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>();
                    await SetRelatedCustPitData(AgentRelatedOutstandingData, _ParamInCustPitData);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
        }


        public async Task SetTopBarData(DataList<GetAgentRelatedOutstandingResult> pList) {
            if (pList.Count > 0) {
                var _RelatedQuery = from item in pList
                                    where (item.wRecCategory == "RELATED_AGENT")
                                    group item by new { item.wSourceIdentity, item.wSourceCName, item.wSourceAgentCode_Display, item.wSourceAgentCName } into x
                                    select new Model.AgentRelatedOutstandingModel {
                                        wSourceIdentity = x.Key.wSourceIdentity,
                                        wSourceCName = x.Key.wSourceCName,
                                        wSourceAgentCode_Display = x.Key.wSourceAgentCode_Display,
                                        wSourceAgentCName = x.Key.wSourceAgentCName,
                                        wIsSameIDNo = x.Max(q => q.wIsSameIDNo),
                                        wIsSameDOB = x.Max(q => q.wIsSameDOB),
                                        wIsManual = x.Max(q => q.wIsManual)
                                    };

                Model.AgentRelatedOutstandingItemModel _osItemModel = new Model.AgentRelatedOutstandingItemModel();

       
                foreach (var item in _RelatedQuery) {
                    RelatedName += (RelatedName == "" ? "" : ",") + item.wSourceCName;
                    string _rule = "";
                    _rule = GetRelatedRule(item.wIsManual, item.wIsSameIDNo, item.wIsSameDOB, item.wSourceIdentity);
                    RelatedRule += (RelatedRule == "" ? "" : " | ") + (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == item.wSourceIdentity).Select(q => q.Title).FirstOrDefault() ?? string.Empty) + "(" + _rule + ")";
                    RelatedAgent = item.wSourceAgentCode_Display + " " + item.wSourceAgentCName;
                }
            }
        }

        public async Task SetRelatedAgentData(DataList<GetAgentRelatedOutstandingResult> pList) {
            if (pList.Count > 0) {
                Model.AgentRelatedOutstandingItemModel _osItemModel = new Model.AgentRelatedOutstandingItemModel();
                OutstandingAgentItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();

                List<Tuple<string, Task<GetSMSAgentOutstandingRp>>> _tasklist = new List<Tuple<string, Task<GetSMSAgentOutstandingRp>>>();
                foreach (var _agent in pList) {
                    _tasklist.Add(new Tuple<string, Task<GetSMSAgentOutstandingRp>>(
                        _agent.wAgentCodeIn,
                        __repository.GetSMSAgentOutstandingAsync(new GetSMSAgentOutstandingRt() { pAgentCodeIn = _agent.wAgentCodeIn })
                        ));
                }

                await Task.WhenAll(_tasklist.Select(s => s.Item2));

                LogData.GetSMSAgentOutstandingData = new List<Tuple<string, GetSMSAgentOutstandingRp>>();
                foreach (var item in _tasklist) {
                    LogData.GetSMSAgentOutstandingData.Add(new Tuple<string, GetSMSAgentOutstandingRp>(item.Item1, await item.Item2));
                }

                foreach (var item in pList) {
                    string _rule = "";
                    string _label = "";
                    _osItemModel = new Model.AgentRelatedOutstandingItemModel();

                    GetSMSAgentOutstandingRp _u = await _tasklist.Where(s => s.Item1 == item.wAgentCodeIn).Select(s => s.Item2).FirstOrDefault();
                    if (_u.wRecordCount > 0) {
                        GetSMSAgentOutstandingResult _result = _u.wLst.FirstOrDefault();

                        if ((_result.RealOutstanding_Sum ?? 0) > 0) {
                            _osItemModel.wOutstandingHKD = _result.RealOutstanding_Sum ?? 0;
                            _osItemModel.wDayPassed = _result.DayPassed ?? 0;
                            _osItemModel.wFreezeAmtHKD = _result.FreezeAmtHKD ?? 0;
                            _osItemModel.wOutstandingDisplay = GetAgentOutstandingString(_result.RealOutstanding_Sum, _result.DayPassed, _result.FreezeAmtHKD);

                            _rule = GetRelatedRule(item.wIsManual, item.wIsSameIDNo, item.wIsSameDOB, item.wSourceIdentity);
                            _label = GetAgentLabel(item.wAgentCodeIn);

                            _osItemModel.wAgentCode_Display = item.wAgentCode_Display;
                            _osItemModel.wAgentCodeIn = item.wAgentCodeIn;
                            _osItemModel.wRelatedCName = item.wRelatedCName;
                            _osItemModel.wRecIdentityDisplay = "(" + (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == item.wRecIdentity).Select(q => q.Title).FirstOrDefault() ?? string.Empty) + ")" + (item.wAgentType == "GAMBLERS" ? "(" + Lang.txtPlayer + ")" : "");
                            _osItemModel.wRecRuleDisplay = _rule != "" ? "[" + _rule + "]" : "";
                            _osItemModel.wAgentType = item.wAgentType;
                            _osItemModel.wIsSameIDNo = item.wIsSameIDNo;
                            _osItemModel.wIsSameDOB = item.wIsSameDOB;
                            _osItemModel.wIsManual = item.wIsManual;
                            _osItemModel.wLabelDisplay = _label;

                            OutstandingAgentItemList.Add(_osItemModel);
                        }
                    }
                }

                RelatedAgentVM.OutstandingItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>(OutstandingAgentItemList);
            }
        }

        public async Task SetRelatedAgentCustData(DataList<GetAgentRelatedOutstandingResult> pList) {
            if (pList.Count > 0) {
                Model.AgentRelatedOutstandingItemModel _osItemModel = new Model.AgentRelatedOutstandingItemModel();
                OutstandingAgentCustItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();

                List<Tuple<string, Task<GetSMSAgentOutstandingRp>>> _tasklist = new List<Tuple<string, Task<GetSMSAgentOutstandingRp>>>();
                foreach (var _agent in pList.Where(q => q.wOutstandingHKD <= 0)) {
                    _tasklist.Add(new Tuple<string, Task<GetSMSAgentOutstandingRp>>(
                        _agent.wAgentCodeIn,
                        __repository.GetSMSAgentOutstandingAsync(new GetSMSAgentOutstandingRt() { pAgentCodeIn = _agent.wAgentCodeIn })
                        ));
                }

                await Task.WhenAll(_tasklist.Select(s => s.Item2));

                if (LogData.GetSMSAgentOutstandingData is null) {
                    LogData.GetSMSAgentOutstandingData = new List<Tuple<string, GetSMSAgentOutstandingRp>>();
                }
                foreach (var item in _tasklist) {
                    LogData.GetSMSAgentOutstandingData.Add(new Tuple<string, GetSMSAgentOutstandingRp>(item.Item1, await item.Item2));
                }

                foreach (var item in pList) {
                    string _rule = "";
                    _osItemModel = new Model.AgentRelatedOutstandingItemModel();
                    GetSMSAgentOutstandingRp _u = new GetSMSAgentOutstandingRp();

                    if (_tasklist.Count() > 0) {
                        if (_tasklist.Where(s => s.Item1 == item.wAgentCodeIn).Select(s => s.Item2).Count() > 0 ) {
                            _u = await _tasklist.Where(s => s.Item1 == item.wAgentCodeIn).Select(s => s.Item2).FirstOrDefault();
                        }
                    }
                    
                    if (_tasklist.Count() > 0 && _u.wRecordCount > 0 && (item.wOutstandingHKD ?? 0) <= 0) {
                        GetSMSAgentOutstandingResult _result = _u.wLst.FirstOrDefault();

                        if ((_result.RealOutstanding_Sum ?? 0) > 0) {
                            _osItemModel.wOutstandingHKD = _result.RealOutstanding_Sum ?? 0;
                            _osItemModel.wDayPassed = _result.DayPassed ?? 0;
                            _osItemModel.wFreezeAmtHKD = _result.FreezeAmtHKD ?? 0;
                            _osItemModel.wOutstandingDisplay = GetAgentOutstandingString(_result.RealOutstanding_Sum, _result.DayPassed, _result.FreezeAmtHKD);

                            _rule = GetRelatedRule(item.wIsManual, item.wIsSameIDNo, item.wIsSameDOB, item.wSourceIdentity);

                            _osItemModel.wAgentCode_Display = item.wAgentCode_Display;
                            _osItemModel.wAgentCodeIn = item.wAgentCodeIn;
                            _osItemModel.wRelatedCName = item.wRelatedCName;
                            _osItemModel.wRecIdentityDisplay = "(" + (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == item.wRecIdentity).Select(q => q.Title).FirstOrDefault() ?? string.Empty) + ")" + (item.wAgentType == "GAMBLERS" ? "(" + Lang.txtPlayer + ")" : "");
                            _osItemModel.wRecRuleDisplay = _rule != "" ? "[" + _rule + "]" : "";
                            _osItemModel.wAgentType = item.wAgentType;
                            _osItemModel.wIsSameIDNo = item.wIsSameIDNo;
                            _osItemModel.wIsSameDOB = item.wIsSameDOB;
                            _osItemModel.wIsManual = item.wIsManual;

                            OutstandingAgentCustItemList.Add(_osItemModel);
                        }
                    } else {
                        _osItemModel.wOutstandingHKD = item.wOutstandingHKD ?? 0;
                        _osItemModel.wDayPassed = item.wDayPassed ?? 0;
                        _osItemModel.wFreezeAmtHKD = 0;
                        _osItemModel.wOutstandingDisplay = GetAgentCustOutstandingString(item.wOutstandingHKD, item.wDayPassed);

                        _rule = GetRelatedRule(item.wIsManual, item.wIsSameIDNo, item.wIsSameDOB, item.wSourceIdentity);

                        _osItemModel.wCustIdentityDisplay = (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == item.wSourceIdentity).Select(q => q.Title + ": ").FirstOrDefault() ?? string.Empty);
                        _osItemModel.wAgentCode_Display = item.wAgentCode_Display;
                        _osItemModel.wAgentCodeIn = item.wAgentCodeIn;
                        _osItemModel.wRelatedCName = item.wRelatedCName;
                        _osItemModel.wRecIdentityDisplay = "(" + (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == item.wRecIdentity).Select(q => q.Title).FirstOrDefault() ?? string.Empty) + ")" + (item.wAgentType == "GAMBLERS" ? "(" + Lang.txtPlayer + ")" : "");
                        _osItemModel.wRecRuleDisplay = _rule != "" ? "[" + _rule + "]" : "";
                        _osItemModel.wAgentType = item.wAgentType;
                        _osItemModel.wIsSameIDNo = item.wIsSameIDNo;
                        _osItemModel.wIsSameDOB = item.wIsSameDOB;
                        _osItemModel.wIsManual = item.wIsManual;

                        OutstandingAgentCustItemList.Add(_osItemModel);
                    }

                }

                RelatedAgentCustVM.OutstandingItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>(OutstandingAgentCustItemList);
            }
        }

        public async Task SetRelatedCustPitData(DataList<GetAgentRelatedOutstandingResult> pList, RecentPitTranDataModel _rollCust) {
            if (pList.Count > 0 || _rollCust != null) {
                var _RelatedQuery = from item in pList
                                    where (item.wSourceIdentity == "PIT_CUST")
                                    group item by new { item.wRefRid } into x
                                    select new RecentPitTranDataModel {
                                        CustomerRID = x.Key.wRefRid ?? 0,
                                        CustType = "PITCUST"
                                    };

                GetRecentPitTranDataRt _rt = new GetRecentPitTranDataRt();
                _rt.pCustomerRidList = _RelatedQuery.ToArray();

                if (_rollCust != null) {
                    _rt.pCustomerRidList = _rt.pCustomerRidList.Concat(new RecentPitTranDataModel[] { _rollCust }).ToArray();
                }

                GetRecentPitTranDataRp _u = await __repository.GetRecentPitTranDataAsync(_rt);

                LogData.GetRecentPitTranData = _u;

                Model.AgentRelatedOutstandingItemModel _osItemModel = new Model.AgentRelatedOutstandingItemModel();
                OutstandingAgentCustItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();

                foreach (var item in _u.wLst) {
                    _osItemModel = new Model.AgentRelatedOutstandingItemModel();

                    _osItemModel.wCustIdentityDisplay = (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == "PIT_CUST").Select(q => q.Title + ": ").FirstOrDefault() ?? string.Empty);
                    _osItemModel.wOutstandingDisplay = GetCustPitDataString(item.wPitTranCount, item.wTotalWinLossAmtHKD, item.wTotalLeaveKTAmtHKD);
                    _osItemModel.wAgentCode_Display = item.wAgentCodeDisplay;
                    _osItemModel.wAgentCodeIn = item.wAgentCodeIn;
                    _osItemModel.wRelatedCName = item.wCustName;

                    OutstandingAgentCustItemList.Add(_osItemModel);
                }

                RelatedCustPitDataVM.OutstandingItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>(OutstandingAgentCustItemList);
            }
        }

        public string GetRelatedRule(string pIsManual, string pIsSameIDNo, string pIsSameDOB, string wSourceIdentity) {
            string _ruleString = "";

            if (pIsSameIDNo == "Y")
                _ruleString = "証件";

            if (pIsSameDOB == "Y")
                _ruleString += (_ruleString == "" ? "" : ",") + "出生日期";

            if (pIsManual == "Y")
                _ruleString += (_ruleString == "" ? "" : ",") + "手動";

            if (wSourceIdentity == "CUST_RELATED") {
                _ruleString += (_ruleString == "" ? "" : ",") + "關聯客人";
            }
            return _ruleString;
        }

        public string GetAgentOutstandingString(decimal? pOutstanding, int? pDayPassed, decimal? pFreezeAmt) {
            string _amtFmt = "{0:###0.####}" + Lang.global_txt10k;
            decimal _amtBase = 10000;
            string _osString = "";
            string _dayPassString = "";

            _osString = string.Format(_amtFmt, pOutstanding / _amtBase);

            if (pDayPassed == null) {
                _dayPassString = string.Empty;
            } else if (pDayPassed == 0) {
                _dayPassString = "(" + Lang.txtOSTodayExpire + ")";
            } else if (pDayPassed < 0) {
                _dayPassString = string.Format("(" + Lang.txtOSDayPassExpiryDate + ")", Math.Abs(pDayPassed.Value).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
            } else {
                _dayPassString = string.Format("(" + Lang.txtOSDayPassFreezeAmt + ")", Math.Abs(pDayPassed.Value).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT), string.Format(_amtFmt, (pFreezeAmt ?? 0) / _amtBase));
            }

            return Lang.txtOutStandStr + _osString + _dayPassString;
        }

        public string GetAgentCustOutstandingString(decimal? pOutstanding, int? pDayPassed) {
            string _amtFmt = "{0:###0.####}" + Lang.global_txt10k;
            decimal _amtBase = 10000;
            string _osString = "";
            string _dayPassString = "";

            _osString = string.Format(_amtFmt, pOutstanding / _amtBase);

            if (pDayPassed == null) {
                _dayPassString = string.Empty;
            } else if (pDayPassed == 0) {
                _dayPassString = "(" + Lang.txtOSTodayExpire + ")";
            } else if (pDayPassed < 0) {
                _dayPassString = string.Format("(" + Lang.txtOSDayPassExpiryDate + ")", Math.Abs(pDayPassed.Value).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
            } else {
                _dayPassString = string.Format("(" + Lang.txtOSDayPassExpired + ")", Math.Abs(pDayPassed.Value).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT));
            }

            return Lang.txtOutStandCustStr + _osString + _dayPassString;
        }

        public string GetCustPitDataString(int? pPitCount, decimal? pWinloss, decimal? pLeaveAmt) {
            string _amtFmt = "{0:###0.####}" + Lang.global_txt10k;
            decimal _amtBase = 10000;

            string _osPitCountString = "";
            string _osWinlossString = "";
            string _osLeaveAmtString = "";

            _osPitCountString = Lang.txtPitCount_OS + ": " + pPitCount.ToString() + Lang.txtTimes;
            _osWinlossString = Lang.txtTotalWinLoss_OS + ": " + ((pWinloss ?? 0) > 0 ? Lang.txtUp : (pWinloss ?? 0) < 0 ? Lang.txtDown : "") + string.Format(_amtFmt, Math.Abs(pWinloss ?? 0) / _amtBase) + Lang.txtHKD;
            _osLeaveAmtString = Lang.txtLeaveAmt_OS + ": " + string.Format(_amtFmt, pLeaveAmt / _amtBase) + Lang.txtHKD;


            return _osPitCountString + Environment.NewLine + _osWinlossString + Environment.NewLine + _osLeaveAmtString;
        }

        public string GetAgentLabel(string pAgentCodeIn) {
            string _label = string.Empty;
            GetByAgentCodeIn_Base _rt = new GetByAgentCodeIn_Base();
            _rt.pAgentCodeIn = pAgentCodeIn;

            GetSMSAgentCreditLabelRp _u = __repository.GetSMSAgentCreditLabel(_rt);
            if (LogData.GetSMSAgentCreditLabelData == null) {
                LogData.GetSMSAgentCreditLabelData = new List<Tuple<string, GetSMSAgentCreditLabelRp>>();
            }
            LogData.GetSMSAgentCreditLabelData.Add(new Tuple<string, GetSMSAgentCreditLabelRp>(pAgentCodeIn, _u));

            if (_u.wRecordCount > 0) {
                _label = string.Join(", ", _u.wLst.Select(s => "<" + s.wTitle + ">").ToList());
            }

            return _label;
        }



        public async void LoadFromLogData(GetAgentRelatedOutstandingRp GetAgentRelatedOutstandingData) {

            if (GetAgentRelatedOutstandingData.wLst.Count() > 0) {
                AgentRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>(GetAgentRelatedOutstandingData.wLst.Where(x => x.wRecCategory == "RELATED_AGENT"));
                AgentCustRelatedOutstandingData = new DataList<GetAgentRelatedOutstandingResult>(GetAgentRelatedOutstandingData.wLst.Where(x => new string[] { "CUST_RELATED_AGENT", "RELATED_AGENT_CUST" }.Contains(x.wRecCategory)));

                if (AgentRelatedOutstandingData.Count > 0) {
                    await SetTopBarData(AgentRelatedOutstandingData);
                    //await SetRelatedAgentData(AgentRelatedOutstandingData);
                    await SetRelatedAgentCustData(AgentCustRelatedOutstandingData);
                    //await SetRelatedCustPitData(AgentCustRelatedOutstandingData);
                }
            }
        }

        public void LoadFromLogData_SetRelatedAgentData(List<Tuple<string, GetSMSAgentOutstandingRp>> GetSMSAgentOutstandingData, List<Tuple<string, GetSMSAgentCreditLabelRp>> GetSMSAgentCreditLabelData) {
            DataList<GetAgentRelatedOutstandingResult> pList = AgentRelatedOutstandingData;
            if (pList.Count > 0) {
                Model.AgentRelatedOutstandingItemModel _osItemModel = new Model.AgentRelatedOutstandingItemModel();
                OutstandingAgentItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();

                List<Tuple<string, GetSMSAgentOutstandingRp>> _tasklist = GetSMSAgentOutstandingData;

                foreach (var item in pList) {
                    string _rule = "";
                    string _label = "";
                    _osItemModel = new Model.AgentRelatedOutstandingItemModel();

                    GetSMSAgentOutstandingRp _u = _tasklist.Where(s => s.Item1 == item.wAgentCodeIn).Select(s => s.Item2).FirstOrDefault();
                    if (_u.wRecordCount > 0) {
                        GetSMSAgentOutstandingResult _result = _u.wLst.FirstOrDefault();

                        if ((_result.RealOutstanding_Sum ?? 0) > 0) {
                            _osItemModel.wOutstandingHKD = _result.RealOutstanding_Sum ?? 0;
                            _osItemModel.wDayPassed = _result.DayPassed ?? 0;
                            _osItemModel.wFreezeAmtHKD = _result.FreezeAmtHKD ?? 0;
                            _osItemModel.wOutstandingDisplay = GetAgentOutstandingString(_result.RealOutstanding_Sum, _result.DayPassed, _result.FreezeAmtHKD);

                            _rule = GetRelatedRule(item.wIsManual, item.wIsSameIDNo, item.wIsSameDOB, item.wSourceIdentity);
                            _label = LoadFromLogData_GetAgentLabel(GetSMSAgentCreditLabelData, item.wAgentCodeIn);

                            _osItemModel.wAgentCode_Display = item.wAgentCode_Display;
                            _osItemModel.wAgentCodeIn = item.wAgentCodeIn;
                            _osItemModel.wRelatedCName = item.wRelatedCName;
                            _osItemModel.wRecIdentityDisplay = "(" + (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == item.wRecIdentity).Select(q => q.Title).FirstOrDefault() ?? string.Empty) + ")" + (item.wAgentType == "GAMBLERS" ? "(" + Lang.txtPlayer + ")" : "");
                            _osItemModel.wRecRuleDisplay = _rule != "" ? "[" + _rule + "]" : "";
                            _osItemModel.wAgentType = item.wAgentType;
                            _osItemModel.wIsSameIDNo = item.wIsSameIDNo;
                            _osItemModel.wIsSameDOB = item.wIsSameDOB;
                            _osItemModel.wIsManual = item.wIsManual;
                            _osItemModel.wLabelDisplay = _label;

                            OutstandingAgentItemList.Add(_osItemModel);
                        }
                    }
                }

                RelatedAgentVM.OutstandingItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>(OutstandingAgentItemList);
            }
        }

        public void LoadFromLogData_SetRelatedCustPitData(GetRecentPitTranDataRp GetRecentPitTranData) {
            DataList<GetAgentRelatedOutstandingResult> pList = AgentCustRelatedOutstandingData;
            if (pList.Count > 0) {

                GetRecentPitTranDataRp _u = GetRecentPitTranData;

                Model.AgentRelatedOutstandingItemModel _osItemModel = new Model.AgentRelatedOutstandingItemModel();
                OutstandingAgentCustItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>();

                foreach (var item in _u.wLst) {
                    _osItemModel = new Model.AgentRelatedOutstandingItemModel();

                    _osItemModel.wCustIdentityDisplay = (AgentRelatedOutstandingIdentityOptLst.Options.Where(q => q.Key == "PIT_CUST").Select(q => q.Title + ": ").FirstOrDefault() ?? string.Empty);
                    _osItemModel.wOutstandingDisplay = GetCustPitDataString(item.wPitTranCount, item.wTotalWinLossAmtHKD, item.wTotalLeaveKTAmtHKD);
                    _osItemModel.wAgentCode_Display = item.wAgentCodeDisplay;
                    _osItemModel.wAgentCodeIn = item.wAgentCodeIn;
                    _osItemModel.wRelatedCName = item.wCustName;

                    OutstandingAgentCustItemList.Add(_osItemModel);
                }

                RelatedCustPitDataVM.OutstandingItemList = new ObservableCollection<Model.AgentRelatedOutstandingItemModel>(OutstandingAgentCustItemList);
            }
        }

        public string LoadFromLogData_GetAgentLabel(List<Tuple<string, GetSMSAgentCreditLabelRp>> GetSMSAgentCreditLabelData, string pAgentCodeIn) {
            string _label = string.Empty;

            GetSMSAgentCreditLabelRp _u = GetSMSAgentCreditLabelData.Where(q => q.Item1 == pAgentCodeIn).Select(s => s.Item2).First();

            if (_u.wLst.Count() > 0) {
                _label = string.Join(", ", _u.wLst.Select(s => "<" + s.wTitle + ">").ToList());
            }

            return _label;
        }


        #endregion






    }

}
