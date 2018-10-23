using GalaSoft.MvvmLight.Command;
using RollsMary.Rolling.Model;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Controls;


namespace RollsMary.Rolling.ViewModel {
    public class BuyChipCurrMthViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BuyChipCurrMthViewModel>(TypeKey);
        }

        #region private properties
        private RollingRepository _repository = new RollingRepository();
        #endregion private properties

        public BuyChipCurrMthViewModel() {

        }

        #region getters and setters

        private ObservableCollection<GetCounterBalDetailsResult> _CounterBalDetails;
        public ObservableCollection<GetCounterBalDetailsResult> CounterBalDetails {
            get { return _CounterBalDetails; }
            set { Set(() => CounterBalDetails, ref _CounterBalDetails, value); }
        }

        private string _TotalAmt;
        public string TotalAmt { get { return _TotalAmt; } set { Set(() => TotalAmt, ref _TotalAmt, value); } }

        #endregion getters and setters

        #region Commands
        private RelayCommand<object> __ExportExcelCommand;
        public RelayCommand<object> ExportExcelCommand {
            get {
                if (__ExportExcelCommand == null) {
                    __ExportExcelCommand = new RelayCommand<object>((pListView) => OnExportExcel(pListView));
                }
                return __ExportExcelCommand;
            }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BUYCHIPCURRMTH;
            //@@ModuleTitle = Lang.txtBuyChipCurrMthRpt;

            this.TitleName = Lang.txtBuyChipCurrMthRpt;
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<GetCounterBalDetailsResult>(pListView);
        //}

        #endregion public functions

        #region private functions
        private async void LoadData() {
            IsBusy = true;
            try {
                TotalAmt = "0.00";
                if (ParamIn is BuyChipCurrMthMessage || ParamIn.bData is BuyChipCurrMthMessage) {
                    BuyChipCurrMthMessage _data = (ParamIn is BuyChipCurrMthMessage) ? ParamIn as BuyChipCurrMthMessage : (ParamIn.bData as BuyChipCurrMthMessage);
                    GetCounterBalDetailsRt _rt = new GetCounterBalDetailsRt();
                    _rt.pLineGrp = _data.pLineGrp;
                    _rt.pCompNo = _data.pCompNo;
                    _rt.pCageCodeIn = _data.pCageCodeIn;
                    _rt.pYearMth = _data.pYearMth;
                    _rt.pCounterChipCode = _data.pCounterChipCode ?? string.Empty;
                    _rt.pShowType = _data.pShowType ?? string.Empty;
                    GetCounterBalDetailsRp _u = await _repository.GetCounterBalDetails(_rt);
                    if (_u.msg == "OK" && _u.wRecordCount > 0) {
                        CounterBalDetails = new ObservableCollection<GetCounterBalDetailsResult>(_u.wLst);
                        //TotalAmt = (CounterBalDetails.Sum(s => s.wAmount) / Utils.AmtBase()).Value.ToString(ConstantString.STR_AMT_FORMAT_TWO);
                        TotalAmt = (CounterBalDetails.Sum(s => s.wAmount) / Utils.AmtBase()).ToString(ConstantString.STR_AMT_FORMAT_TWO);
                    } else {
                        if (CounterBalDetails != null) {
                            CounterBalDetails.Clear();
                        }
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnExportExcel(object pListView) {
            if (pListView is ListView) {
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetCounterBalDetailsResult>(pListView as ListView);
            }
        }
        #endregion private functions
    }
}
