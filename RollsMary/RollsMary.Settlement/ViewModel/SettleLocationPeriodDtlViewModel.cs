using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.Settlement.ViewModel {
    public class SettleLocationPeriodDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleLocationPeriodDtlViewModel>(TypeKey);
        }

        private ISettlementRepository _repository;
        public SettleLocationPeriodDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.SETTLELOCATIONPERIODDTL;
            //ModuleTitle = "SettleLocationPeriodDtl";
            SetDtlTitleName(Lang.global_PopUpSettleLocationPeriod);
            base.Set_ViewModel();
        }

        #region getter and setter


        private ObservableCollection<GetSettleLocationPeriodResult> __PeriodLst;
        public ObservableCollection<GetSettleLocationPeriodResult> PeriodLst { get { return __PeriodLst; } set { Set(() => PeriodLst, ref __PeriodLst, value); } }

        private GetSettleLocationPeriodResult __SelectedItem;
        public GetSettleLocationPeriodResult SelectedItem {
            get { return __SelectedItem; }
            set {
                Set(() => SelectedItem, ref __SelectedItem, value);
                if (value != null) {
                    UcDateVM.wYearMth = value.wYearMth;
                }
            }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                    _UcDateVM.wYearMth = DateTime.UtcNow.AddHours(8).ToString(ConstantString.STR_DATE_YEARMTH);
                }
                return _UcDateVM;
            }
        }
        #endregion getter and setter

        #region ICommand
        //private ICommand __SelectionChangedCommand;
        //public ICommand RefNo_LostFocusCommand {
        //    get {
        //        if (__SelectionChangedCommand == null) {
        //            __SelectionChangedCommand = new RelayCommand<GetSettleLocationPeriodResult>((obj) => SelectionChanged(obj));
        //        }
        //        return __SelectionChangedCommand;
        //    }
        //}
        #endregion
        #region public function
        public override void Preload() {
            base.Preload();
            LoadPeriod();
        }

        public override bool Before_SaveCommand() {
            if (SelectedItem == null) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                return false;
            }
            return base.Before_SaveCommand();
        }

        public async override void Run_SaveCommand() {
            base.Run_SaveCommand();
            var _rtn = await _repository.UpdateMSYSValueByRowID(SelectedItem.wLocationGrp, SelectedItem.wRowID, UcDateVM.wYearMth);
            if (_rtn == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + Environment.NewLine + Lang.ResourceManager.GetString(_rtn, System.Threading.Thread.CurrentThread.CurrentUICulture));
            }
        }
        #endregion

        #region private function
        //private void SelectionChanged(GetSettleLocationPeriodResult obj) {
        //    var _selectedItem = (GetSettleLocationPeriodResult)obj;
        //    //var _tempDateTime = Convert.ToDateTime(_selectedItem.wYearMth.Insert(4, "-") + "-01").AddMonths(1);
        //    UcDateVM.wYearMth = _selectedItem.wYearMth;
        //}
        private async void LoadPeriod() {
            var _rtn = await _repository.GetSettleLocationPeriod(LoginInfo.wLineGrp, ParamIn.bFunctionCd == ViewModelCode.SETTLETRANCOMPLEXLST ? "ALL" : LoginInfo.wCompLocationGrp);
            if (_rtn.msg == "OK") {
                PeriodLst = new ObservableCollection<GetSettleLocationPeriodResult>(_rtn.wLst);
                SelectedItem = PeriodLst.Where(x => x.wLocationGrp == (ParamIn.bFunctionCd == ViewModelCode.SETTLETRANCOMPLEXLST ? "ALL" : LoginInfo.wCompLocationGrp)).FirstOrDefault();
            }
        }
        #endregion
    }
}
