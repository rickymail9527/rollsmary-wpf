using RollsMary.Agent.AgentService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardAgentIOUViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMDashboardAgentIOUViewModel>(TypeKey);
        }

        #region private properties


        private AuthorizedModel __Authorized = null;

        private Service.IAgentRepository __repository;
        private ModelBase __checkActionCodeParam;


        private UcPagerViewModel _ALLIOUTrace_UcPagerVM;
        private ObservableCollection<GetAgentSummary_AllIOUTraceResult> __agentSummary_ALLIOUTraceDataList = new ObservableCollection<GetAgentSummary_AllIOUTraceResult>();
        private string __agentCodeIn;
        private string __type;
        private string __creditControlPeriodType = "";
        public string CreditControlPeriodType { get { return __creditControlPeriodType; } set { __creditControlPeriodType = value; _ALLIOUTrace_UcPagerVM.PageNum = 1; } }
        private string __CreditControlStatusItem = "ALL";

        public string CreditControlStatusItem {
            get { return __CreditControlStatusItem; }
            set {
                Set(() => CreditControlStatusItem, ref __CreditControlStatusItem, value);

                SelectedIOUTraceIncl_IOU =
                SelectedIOUTraceIncl_CashIOU =
                SelectedIOUTraceIncl_Operate =
                SelectedIOUTraceIncl_Foreign = false;

                switch (value) {
                    case "ALL":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Operate =
                        SelectedIOUTraceIncl_Foreign = true;
                        break;

                    case "IOU":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU = true;
                        break;

                    case "Y":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Operate = true;
                        break;

                    case "F":
                        SelectedIOUTraceIncl_IOU =
                        SelectedIOUTraceIncl_CashIOU =
                        SelectedIOUTraceIncl_Foreign = true;
                        break;
                }
                //Load_AgentSummary_ALLIOUTrace();
                _ALLIOUTrace_UcPagerVM.PageNum = 1;
            }
        }

        private bool __selectedIOUTraceIncl_IOU = true;

        public bool SelectedIOUTraceIncl_IOU {
            get {
                bool _rtn = __selectedIOUTraceIncl_IOU;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_IOU, ref __selectedIOUTraceIncl_IOU, value); }
        }

        private bool __selectedIOUTraceIncl_CashIOU = true;

        public bool SelectedIOUTraceIncl_CashIOU {
            get {
                bool _rtn = __selectedIOUTraceIncl_CashIOU;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_CashIOU, ref __selectedIOUTraceIncl_CashIOU, value); }
        }

        private bool __selectedIOUTraceIncl_Operate = true;

        public bool SelectedIOUTraceIncl_Operate {
            get {
                bool _rtn = __selectedIOUTraceIncl_Operate;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_Operate, ref __selectedIOUTraceIncl_Operate, value); }
        }

        private bool __selectedIOUTraceIncl_Foreign = true;

        public bool SelectedIOUTraceIncl_Foreign {
            get {
                bool _rtn = __selectedIOUTraceIncl_Foreign;
                return _rtn;
            }
            set { Set(() => SelectedIOUTraceIncl_Foreign, ref __selectedIOUTraceIncl_Foreign, value); }
        }

        private bool __show2ndShareHolderIOU = true;

        public bool Show2ndShareHolderIOU {
            get {
                bool _rtn = __show2ndShareHolderIOU;
                return _rtn;
            }
            set { Set(() => Show2ndShareHolderIOU, ref __show2ndShareHolderIOU, value); }
        }

        private bool __IsCreditControlBusy;

        public bool IsCreditControlBusy {
            get { return __IsCreditControlBusy; }
            set { Set(() => IsCreditControlBusy, ref __IsCreditControlBusy, value); }
        }

        private UcAgentLabelMDViewModel __UcAgentLabelMDViewModel;
        public UcAgentLabelMDViewModel UcAgentLabelMDViewModel {
            get {
                if (__UcAgentLabelMDViewModel == null) {
                    __UcAgentLabelMDViewModel = new UcAgentLabelMDViewModel();
                    __UcAgentLabelMDViewModel.wFunctionCd = ViewModelCode.CRMDASH_AGENTIOU;
                }
                return __UcAgentLabelMDViewModel;
            }
        }

        #endregion private properties

        public CRMDashboardAgentIOUViewModel(Service.IAgentRepository rp) {
            __repository = rp;
            //LoadData();
        }

        #region commands

        #endregion commands

        #region getters and setters

        public ObservableCollection<GetAgentSummary_AllIOUTraceResult> AgentSummary_ALLIOUTraceDataList {
            get { return __agentSummary_ALLIOUTraceDataList; }
            private set {
                Set(() => AgentSummary_ALLIOUTraceDataList, ref __agentSummary_ALLIOUTraceDataList, value);
            }
        }


        public UcPagerViewModel ALLIOUTrace_UcPagerVM {
            get {
                if (_ALLIOUTrace_UcPagerVM == null) {
                    _ALLIOUTrace_UcPagerVM = new UcPagerViewModel();
                    _ALLIOUTrace_UcPagerVM.PropertyChanged += _ALLIOUTrace_UcPagerVM_PropertyChanged;
                }
                return _ALLIOUTrace_UcPagerVM;
            }
        }

        public string AgentCodeIn { get { return __agentCodeIn; } set { __agentCodeIn = value; } }
        public string Type { get { return __type; } set { __type = value; } }

        #endregion

        #region public functions
        public override void Set_ViewModel() {

        }

        public override void Preload() {
            base.Preload();
        }

        #endregion public functions

        #region private functions

        public async void LoadData(string pAgentCodeIn, string pAgentType) {
            this.AgentCodeIn = pAgentCodeIn;
            this.Type = pAgentType;
            try {
                IsCreditControlBusy = true;
                DateTime? _startDate = DateTime.Today;
                if (CreditControlPeriodType == "ALL") {
                    _startDate = null;
                } else if (CreditControlPeriodType == "WEEK" || string.IsNullOrEmpty(CreditControlPeriodType)) {
                    _startDate = DateTime.Today.AddDays(-7).Date;
                } else if (CreditControlPeriodType == "MONTH") {
                    _startDate = DateTime.Today.AddMonths(-1).Date;
                } else if (CreditControlPeriodType == "YEAR") {
                    _startDate = DateTime.Today.AddYears(-1).Date;
                } else {
                    _startDate = null;
                }
                string _includeTraceType = "";
                _includeTraceType = ((SelectedIOUTraceIncl_IOU) ? "|IOU|" : "") +
                                    ((SelectedIOUTraceIncl_CashIOU) ? "|CIOU|" : "") +
                                    ((SelectedIOUTraceIncl_Operate) ? "|Y|" : "") +
                                    ((SelectedIOUTraceIncl_Foreign) ? "|F|" : "");
                GetAgentSummary_ALLIOUTraceRp _allIOUTraceRp = await __repository.GetAgentSummary_ALLIOUTrace(new GetAgentSummary_ALLIOUTraceRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pDnAgentCodeIn = "",
                    pShow2ndShareIOU = Show2ndShareHolderIOU ? "Y" : "N",
                    pStartDateTime = _startDate,
                    pIncludeTraceType = _includeTraceType,
                    bSort = ALLIOUTrace_UcPagerVM.SortParam,
                    bPageNum = ALLIOUTrace_UcPagerVM.PageNum,
                    bPageSize = ALLIOUTrace_UcPagerVM.PageSize
                });
                AgentSummary_ALLIOUTraceDataList = new ObservableCollection<GetAgentSummary_AllIOUTraceResult>(_allIOUTraceRp.wLst);
                ALLIOUTrace_UcPagerVM.RecordCount = AgentSummary_ALLIOUTraceDataList.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
            } finally {
                IsCreditControlBusy = false;
            }
        }

        private void _ALLIOUTrace_UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData(this.AgentCodeIn, this.Type);
                    break;
            }
        }

        #endregion private functions


    }
}
