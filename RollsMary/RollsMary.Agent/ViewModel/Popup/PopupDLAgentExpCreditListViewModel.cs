using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;

namespace RollsMary.Agent.ViewModel.Popup {

    public class PopupDLAgentExpCreditListViewModel : ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupDLAgentExpCreditListViewModel>(TypeKey);
        }

        private AgentRepository __repository = new AgentRepository();
        private Share.Helper.Converters.Amount10kConvertor __converter_10K = new Share.Helper.Converters.Amount10kConvertor();
        private GetDLAgentExpCreditRp __dlAgentExpCreditRp = new GetDLAgentExpCreditRp();


        //private GetAgentSummary_CapitalTran_DtlRp __PopHoldChipRp = new GetAgentSummary_CapitalTran_DtlRp();
        //private GetAgentSummary_ChipTran_DtlRp __PopChipTranRp = new GetAgentSummary_ChipTran_DtlRp();
        //private GetIOUPenalty_ByMTypeRp __PopIOUPenalty_ByMTypeRp = new GetIOUPenalty_ByMTypeRp();
        //private GetRollChkSum_ByCurrCodeRp _PopRollChkSumRp = new GetRollChkSum_ByCurrCodeRp();
        //private GetRollChkSum_ByCurrCode_InstantRp _PopRollChkSum_InstantRp = new GetRollChkSum_ByCurrCode_InstantRp();
        //private GetChipTranRp _PopChipTranRp = new GetChipTranRp();
        //private GetCapitalTranDtl_ByCompRp _PopMthInterestByCompRp = new GetCapitalTranDtl_ByCompRp();


        public PopupDLAgentExpCreditListViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPLIST;
            ModuleTitle = "";
            TitleName = Lang.txtDetailInfo;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (ParamIn != null) {
                DisplayView = ((PopupDLAgentExpCreditListModel)ParamIn).pView;
                DataSet = ((PopupDLAgentExpCreditListModel)ParamIn).pDataSet;
                // DataSet_Summary = ((PopupDLAgentExpCreditListModel)ParamIn).pDataSet_Summary;
                ModuleTitle = ((PopupDLAgentExpCreditListModel)ParamIn).pTitle;
                TitleName = ((PopupDLAgentExpCreditListModel)ParamIn).pTitle;
                Title = ((PopupDLAgentExpCreditListModel)ParamIn).pTitle;
                RecordCount = DataSet.Count;
            }
            Set_CommandEnable(CommandLst.ExportCommand, false);//應為PUPUPLIST這funcitonCd已經有地方用到，而這個界面不需要匯出
            InitDetailCol();
            LoadDetail();
            base.Preload();
        }

        private void InitDetailCol() {
            GridViewColumn _Col_wExpAgentCode = new GridViewColumn { Header = Lang.mAgentCode, CellTemplate = Application.Current.FindResource("Template_AgentCode_wAgentCode") as DataTemplate };
            GridViewColumn _Col_wExpCreditAmt = new GridViewColumn { Header = Lang.txtExpCreditAmt, DisplayMemberBinding = new Binding("wExpCreditAmtString") }; //{ StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wExpUnlimtedCredit = new GridViewColumn { Header = Lang.txtExpUnlimitedCredit, DisplayMemberBinding = new Binding("wUnlimitedCredit") };

            DisplayView_Detail = new GridView();
            switch (pPageName) {
                case "PopupDLAgentExpCredit":
                    DisplayView_Detail.Columns.Add(_Col_wExpAgentCode);
                    DisplayView_Detail.Columns.Add(_Col_wExpCreditAmt);
                    DisplayView_Detail.Columns.Add(_Col_wExpUnlimtedCredit);
                    break;
            }
        }


        private object __selectedDataSet;
        public object selectedDataSet {
            get { return __selectedDataSet; }
            set {
                Set(() => selectedDataSet, ref __selectedDataSet, value);
                //Run_ResetCommand();
                if (selectedDataSet != null) {
                    switch (pPageName) {
                        case "PopupAgentExpCredit":
                            if ((selectedDataSet is GetDLAgentExpCreditResult)) {
                                InitDetailCol();
                                __UcPagerVM.PageNum = 1;
                            }
                            break;
                    }
                }
            }
        }

        private void LoadDetail() {
            IsBusy = true;
            switch (pPageName) {
                case "PopupDLAgentExpCredit":
                    LoadPopupDetail();
                    break;
            }
            IsBusy = false;
        }
        private async void LoadPopupDetail() {
            __dlAgentExpCreditRp =
                         await __repository.GetDLAgentExpCredit(new GetDLAgentExpCreditRt() { pAgentCodeIn = wAgentCodeIn });
            if (__dlAgentExpCreditRp.msg == "OK") {
                if (__dlAgentExpCreditRp.wLst.Count() > 0) {
                    DataSet_Detail = new List<object>(__dlAgentExpCreditRp.wLst);
                    // __UcPagerVM.RecordCount = __dlAgentExpCreditRp.wLst.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    DataSet_Detail = new List<object>();
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __dlAgentExpCreditRp.msg);
            }
        }

        private Visibility __VisSubHeader = Visibility.Collapsed;
        public Visibility VisSubHeader {
            get { return __VisSubHeader; }
            set { Set(() => VisSubHeader, ref __VisSubHeader, value); }
        }

        private Visibility _VisShowInternalTran = Visibility.Visible;

        public Visibility VisShowInternalTran { get { return _VisShowInternalTran; } set { Set(() => VisShowInternalTran, ref _VisShowInternalTran, value); } }

        private bool _IsShowInternalTran;

        public bool IsShowInternalTran {
            get { return _IsShowInternalTran; }
            set {
                Set(() => IsShowInternalTran, ref _IsShowInternalTran, value);
                LoadDetail();
            }
        }

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadDetail();
                    break;
            }
        }

        private string __pPageName;
        public string pPageName {
            get { return __pPageName; }
            set { Set(() => pPageName, ref __pPageName, value); }
        }

        private GridView __DisplayView;
        public GridView DisplayView { get { return __DisplayView; } set { Set(() => DisplayView, ref __DisplayView, value); } }

        private GridView __DisplayView_Detail;
        public GridView DisplayView_Detail { get { return __DisplayView_Detail; } set { Set(() => DisplayView_Detail, ref __DisplayView_Detail, value); } }

        private List<object> __DataSet;
        public List<object> DataSet { get { return __DataSet; } set { Set(() => DataSet, ref __DataSet, value); } }

        private List<object> __DataSet_Detail;
        public List<object> DataSet_Detail {
            get { return __DataSet_Detail; }
            set {
                Set(() => DataSet_Detail, ref __DataSet_Detail, value);
            }
        }

        private List<PopupList_Summary> __DataSet_Summary;
        public List<PopupList_Summary> DataSet_Summary { get { return __DataSet_Summary; } set { Set(() => DataSet_Summary, ref __DataSet_Summary, value); } }

        private string _Title;
        public string Title { get { return _Title; } set { Set(() => Title, ref _Title, value); } }

        private string __wAgentCodeIn;
        public string wAgentCodeIn {
            get { return __wAgentCodeIn; }
            set { Set(() => wAgentCodeIn, ref __wAgentCodeIn, value); }
        }


        private int __RecordCount = 0;
        public int RecordCount { get { return __RecordCount; } set { Set(() => RecordCount, ref __RecordCount, value); } }

        private int __DetailRecordCount = 0;
        public int DetailRecordCount { get { return __DetailRecordCount; } set { Set(() => DetailRecordCount, ref __DetailRecordCount, value); } }

        private string Convert_10K(decimal? pvalue) {
            bool isUnlimtedCredit = (((pvalue ?? 0) == 999) ? true : false);
            if (isUnlimtedCredit) {
                return "";
            } else {
                return ((decimal)__converter_10K.Convert(pvalue ?? 0, null, null, null)).ToString(Share.Global.Constants.ConstantString.STR_AMT_FORMAT);
            }

        }
    }
}