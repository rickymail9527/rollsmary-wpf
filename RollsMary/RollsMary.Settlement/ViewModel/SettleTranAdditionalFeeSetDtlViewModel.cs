using GalaSoft.MvvmLight.Command;
using RollsMary.Settlement.SettlementService;
using RollsMary.Settlement.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleTranAdditionalFeeSetDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                //_UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleTranAdditionalFeeSetDtlViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public SettleTranAdditionalFeeSetDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        public ICommand _AddAgentAcc;
        public ICommand AddAgentAcc {
            get {
                if (_AddAgentAcc == null) {
                    _AddAgentAcc = new RelayCommand(() => this.OnAddAgentAccCommand(), () => true);
                }
                return _AddAgentAcc;
            }
        }

        private ICommand _DelGrid;
        public ICommand DelGrid {
            get {
                if (_DelGrid == null) {
                    _DelGrid = new RelayCommand<object>((param) => DelData(param));
                }
                return _DelGrid;
            }
        }

        private string _AgentCategoryType;
        public string AgentCategoryType {
            get { return _AgentCategoryType; }
            set {
                Set(() => AgentCategoryType, ref _AgentCategoryType, value);
                //AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLstResult>();

                RaisePropertyChanged("Vis_AgentCode");
                RaisePropertyChanged("Vis_YearMth");
                RaisePropertyChanged("Vis_FreeText");
            }
        }

        private string _wValue_Text;
        public string wValue_Text {
            get { return _wValue_Text; }
            set {
                Set(() => wValue_Text, ref _wValue_Text, value);
            }
        }

        private string _wRemark;
        public string wRemark {
            get { return _wRemark; }
            set {
                Set(() => wRemark, ref _wRemark, value);
            }
        }

        private bool _Vis_AgentCode;
        public bool Vis_AgentCode { get { return (AgentCategoryType != "RESERVED_ACC_NO"); } set { Set(() => Vis_AgentCode, ref _Vis_AgentCode, value); } }

        private bool _Vis_YearMth;
        public bool Vis_YearMth { get { return (AgentCategoryType == "COMP_ACC" || AgentCategoryType == "SPECAPP_M_ACC"); } set { Set(() => Vis_YearMth, ref _Vis_YearMth, value); } }

        private bool _Vis_FreeText;
        public bool Vis_FreeText { get { return (AgentCategoryType == "RESERVED_ACC_NO"); } set { Set(() => Vis_FreeText, ref _Vis_FreeText, value); } }

        //private ObservableCollection<GetAgentCategoryLstResult> _AgentCategoryLstResult;
        //public ObservableCollection<GetAgentCategoryLstResult> AgentCategoryLstResult {
        //    get { return _AgentCategoryLstResult; }
        //    set { Set(() => AgentCategoryLstResult, ref _AgentCategoryLstResult, value); }
        //}

        //private ObservableCollection<GetAgentCategoryLstResult> _CurAgentCategoryLstResult;
        //public ObservableCollection<GetAgentCategoryLstResult> CurAgentCategoryLstResult {
        //    get { return _CurAgentCategoryLstResult; }
        //    set { Set(() => CurAgentCategoryLstResult, ref _CurAgentCategoryLstResult, value); }
        //}

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentCodeVM;
            }
        }

        private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM;
        public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM {
            get {
                //Load when using control
                if (_UcDateVM == null) {
                    _UcDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
                    _UcDateVM.IsShowYearMth = true;
                }
                return _UcDateVM;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEADDFEESETDTLT;
            SetDtlTitleName(Lang.typeSETTLEADDFEESETDTLT_Core);

             //AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLstResult>();
            //AgentCategoryType = "COMP_ACC";

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //if (!AgentCategoryLstResult.Any()) {
            //    ShowMessage(DialogType.Caution, Lang.txtMsgNoRecord);
            //    return false;
            //}
            //foreach (var item in AgentCategoryLstResult) {
            //    if (CurAgentCategoryLstResult.Where(w => w.wType == item.wType && w.wYearMth == item.wYearMth && w.wValue == item.wValue).Any()) {
            //        ShowMessage(DialogType.Caution, Lang.global_msgRecordExist + " : " + item.wValue_Display);
            //        return false;
            //    }
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }


        #endregion

        #region private Function
        private async void SaveData() {
            //foreach (var item in AgentCategoryLstResult) {
            //    item.wUpdBy = base.UpdateUserRid ?? 0;
            //}

            //SetBaseRp _rtn = await _repository.SetAgentCategory(AgentCategoryLstResult.ToList(), 'I');
            //if (_rtn.msg == "OK") {
            //    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
            //    base.Run_CloseCommand();
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            //}
        }

        private void OnAddAgentAccCommand() {
            //if (AgentCategoryType == "COMP_ACC" || AgentCategoryType == "SPECAPP_M_ACC") {
            //    if (UcAgentCodeVM.AgentData == null) {
            //        ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            //    } else {
            //        if (AgentCategoryLstResult.Where(w => w.wValue == UcAgentCodeVM.wAgentCodeIn).Any()) {
            //            ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
            //        } else {
            //            AgentCategoryLstResult.Add(new GetAgentCategoryLstResult { wType = AgentCategoryType, wValue = UcAgentCodeVM.wAgentCodeIn, wValue_Display = UcAgentCodeVM.wAgentCode_DisPlay, wYearMth = UcDateVM.wYearMth, wRemark = wRemark ?? "" });
            //            RaisePropertyChanged("AgentCategoryLstResult");
            //        }
            //    }
            //} else if (AgentCategoryType == "RESERVED_ACC_NO") {
            //    if (string.IsNullOrEmpty(wValue_Text)) {
            //        ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            //    } else {
            //        if (AgentCategoryLstResult.Where(w => w.wValue == wValue_Text).Any()) {
            //            ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
            //        } else {
            //            AgentCategoryLstResult.Add(new GetAgentCategoryLstResult { wType = AgentCategoryType, wValue = wValue_Text, wValue_Display = wValue_Text, wYearMth = "", wRemark = wRemark ?? "" });
            //            RaisePropertyChanged("AgentCategoryLstResult");
            //        }
            //    }
            //} else if (AgentCategoryType == "OTHER_LINEGRP_ACC") {
            //    if (UcAgentCodeVM.AgentData == null) {
            //        ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            //    } else {
            //        if (AgentCategoryLstResult.Where(w => w.wValue == UcAgentCodeVM.wAgentCodeIn).Any()) {
            //            ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
            //        } else {
            //            AgentCategoryLstResult.Add(new GetAgentCategoryLstResult { wType = AgentCategoryType, wValue = UcAgentCodeVM.wAgentCodeIn, wValue_Display = UcAgentCodeVM.wAgentCode_DisPlay, wYearMth = "", wRemark = wRemark ?? "" });
            //            RaisePropertyChanged("AgentCategoryLstResult");
            //        }
            //    }
            //} else if (AgentCategoryType == "SPECIAL_CASH_ACC") {
            //    if (UcAgentCodeVM.AgentData == null) {
            //        ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            //    } else {
            //        if (AgentCategoryLstResult.Where(w => w.wValue == UcAgentCodeVM.wAgentCodeIn).Any()) {
            //            ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
            //        } else {
            //            AgentCategoryLstResult.Add(new GetAgentCategoryLstResult { wType = AgentCategoryType, wValue = UcAgentCodeVM.wAgentCodeIn, wValue_Display = UcAgentCodeVM.wAgentCode_DisPlay, wYearMth = "", wRemark = wRemark ?? "" });
            //            RaisePropertyChanged("AgentCategoryLstResult");
            //        }
            //    }
            //} else if (AgentCategoryType == "SPECIAL_M_ACC") {
            //    if (UcAgentCodeVM.AgentData == null) {
            //        ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            //    } else {
            //        if (AgentCategoryLstResult.Where(w => w.wValue == UcAgentCodeVM.wAgentCodeIn).Any()) {
            //            ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
            //        } else {
            //            AgentCategoryLstResult.Add(new GetAgentCategoryLstResult { wType = AgentCategoryType, wValue = UcAgentCodeVM.wAgentCodeIn, wValue_Display = UcAgentCodeVM.wAgentCode_DisPlay, wYearMth = "", wRemark = wRemark ?? "" });
            //            RaisePropertyChanged("AgentCategoryLstResult");
            //        }
            //    }
            //}
        }

        private void DelData(object pRecord) {
            //AgentCategoryLstResult.Remove((GetAgentCategoryLstResult)pRecord);
            RaisePropertyChanged("AgentCategoryLstResult");
        }

        private async void LoadData() {
            //try {
            //    GetAgentCategoryLstRt _rt = new GetAgentCategoryLstRt();
            //    _rt.pType = "";
            //    _rt.pYearMth = "";
            //    _rt.bPageNum = 1;
            //    _rt.bPageSize = 999999;
            //    GetAgentCategoryLstRp _c = await _repository.GetAgentCategoryLst(_rt);
            //    if (_c.msg == "OK") {
            //        if (_c.wRecordCount > 0) {
            //            CurAgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLstResult>(_c.wLst);
            //        }
            //    }
            //} catch (System.Exception) {
            //    throw;
            //}
        }
        #endregion
    }
}
