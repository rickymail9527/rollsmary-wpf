using GalaSoft.MvvmLight.Command;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class InActiveAgentWhiteListDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                //_UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<InActiveAgentWhiteListDtlViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion

        #region Constructor
        public InActiveAgentWhiteListDtlViewModel(IMasterRepository repository) {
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

        //private string _AgentCategoryType;
        //public string AgentCategoryType {
        //    get { return _AgentCategoryType; }
        //    set {
        //        Set(() => AgentCategoryType, ref _AgentCategoryType, value);
        //        AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>();

        //        RaisePropertyChanged("Vis_AgentCode");
        //        RaisePropertyChanged("Vis_YearMth");
        //        RaisePropertyChanged("Vis_FreeText");
        //    }
        //}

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

        //private bool _Vis_AgentCode;
        //public bool Vis_AgentCode { get { return (AgentCategoryType != "RESERVED_ACC_NO"); } set { Set(() => Vis_AgentCode, ref _Vis_AgentCode, value); } }

        //private bool _Vis_YearMth;
        //public bool Vis_YearMth { get { return (AgentCategoryType == "COMP_ACC" || AgentCategoryType == "SPECAPP_M_ACC"); } set { Set(() => Vis_YearMth, ref _Vis_YearMth, value); } }

        //private bool _Vis_FreeText;
        //public bool Vis_FreeText { get { return (AgentCategoryType == "RESERVED_ACC_NO"); } set { Set(() => Vis_FreeText, ref _Vis_FreeText, value); } }

        private ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> _AgentCategoryLstResult;
        public ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> AgentCategoryLstResult {
            get { return _AgentCategoryLstResult; }
            set { Set(() => AgentCategoryLstResult, ref _AgentCategoryLstResult, value); }
        }

        private ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> _CurAgentCategoryLstResult;
        public ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult> CurAgentCategoryLstResult {
            get { return _CurAgentCategoryLstResult; }
            set { Set(() => CurAgentCategoryLstResult, ref _CurAgentCategoryLstResult, value); }
        }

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

        //private RollsMary.Base.ViewModel.UserControls.UcDateViewModel _UcDateVM;
        //public RollsMary.Base.ViewModel.UserControls.UcDateViewModel UcDateVM {
        //    get {
        //        //Load when using control
        //        if (_UcDateVM == null) {
        //            _UcDateVM = new RollsMary.Base.ViewModel.UserControls.UcDateViewModel();
        //            _UcDateVM.IsShowYearMth = true;
        //        }
        //        return _UcDateVM;
        //    }
        //}
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.INACTIVEAGENTDTL;
            SetDtlTitleName(Lang.typeINACTIVEAGENTWHITELISTDTL_Core);

            AgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>();
            //AgentCategoryType = "COMP_ACC";

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (!AgentCategoryLstResult.Any()) {
                ShowMessage(DialogType.Caution, Lang.txtMsgNoRecord);
                return false;
            }
            foreach (var item in AgentCategoryLstResult) {
                if (CurAgentCategoryLstResult.Where(w => w.wValue == item.wValue).Any()) {
                    ShowMessage(DialogType.Caution, Lang.global_msgRecordExist + " : " + item.wValue_Display);
                    return false;
                }
            }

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
            DataList<GetAgentCategoryLstResult> AgentCategoryLstResultV2 = new DataList<GetAgentCategoryLstResult>();

            foreach (var item in AgentCategoryLstResult) {
                item.wUpdBy = base.UpdateUserRid ?? 0;
                AgentCategoryLstResultV2.Add(new GetAgentCategoryLstResult {
                    RowID = item.RowID,
                    wType = item.wType,
                    wValue = item.wValue,
                    wYearMth = item.wYearMth ?? "",
                    wValue_Display = item.wValue_Display,
                    wUpdBy = item.wUpdBy,
                    wUpdDt = item.wUpdDt,
                    wUpdByCName = item.wUpdByCName,
                    wRemark = item.wRemark,
                    wRecordCount = item.wRecordCount

                });
            }

            SetBaseRp _rtn = await _repository.SetAgentCategory(AgentCategoryLstResultV2.ToList(), 'I');
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void OnAddAgentAccCommand() {
            //R#43700 OP#16359 [好e投]1.設定好E投 [特批M戶口] 20180206 if (AgentCategoryType == "COMP_ACC") {

            if (UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            } else {
                if (AgentCategoryLstResult.Where(w => w.wValue == UcAgentCodeVM.wAgentCodeIn).Any()) {
                    ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
                } else {
                    AgentCategoryLstResult.Add(new GetAgentCategoryLst_ByAgentCodeInResult { wType = "INACTIVE_WHITELST_ACC", wValue = UcAgentCodeVM.wAgentCodeIn, wValue_Display = UcAgentCodeVM.wAgentCode_DisPlay, wRemark = wRemark ?? "" });
                    RaisePropertyChanged("AgentCategoryLstResult");
                }
            }

        }

        private void DelData(object pRecord) {
            AgentCategoryLstResult.Remove((GetAgentCategoryLst_ByAgentCodeInResult)pRecord);
            RaisePropertyChanged("AgentCategoryLstResult");
        }

        private async void LoadData() {
            try {
                GetAgentCategoryLst_ByAgentCodeInRt _rt = new GetAgentCategoryLst_ByAgentCodeInRt();
                _rt.pType = "INACTIVE_WHITELST_ACC";
                _rt.bPageNum = 1;
                _rt.bPageSize = 999999;
                GetAgentCategoryLst_ByAgentCodeInRp _c = await _repository.GetAgentCategoryLst_ByAgentCodeInAsync(_rt);
                if (_c.msg == "OK") {
                    if (_c.wRecordCount > 0) {
                        CurAgentCategoryLstResult = new ObservableCollection<GetAgentCategoryLst_ByAgentCodeInResult>(_c.wLst);
                    }
                }
            } catch (System.Exception) {
                throw;
            }
        }
        #endregion
    }
}
