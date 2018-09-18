using GalaSoft.MvvmLight.Command;
using RollsMary.Settlement.Model;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Settlement.ViewModel {
    public class SettleItemDrinkSetDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                //_UcAgentCodeVM.PropertyChanged -= _UcAgentCodeVM_PropertyChanged;
                _UcAgentCodeVM.Reset();
                _UcAgentCodeVM = null;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SettleItemDrinkSetDtlViewModel>(TypeKey);
        }

        #region private properties
        private ISettlementRepository _repository;
        #endregion

        #region Constructor
        public SettleItemDrinkSetDtlViewModel(ISettlementRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        public ICommand _AddObject;
        public ICommand AddObject {
            get {
                if (_AddObject == null) {
                    _AddObject = new RelayCommand(() => this.OnAddObjectCommand(), () => true);
                }
                return _AddObject;
            }
        }

        private ICommand _DelObject;
        public ICommand DelObject {
            get {
                if (_DelObject == null) {
                    _DelObject = new RelayCommand<object>((param) => DelData(param));
                }
                return _DelObject;
            }
        }

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); } }

        private decimal _wDefaultPoint;
        public decimal wDefaultPoint {
            get { return _wDefaultPoint; }
            set { Set(() => wDefaultPoint, ref _wDefaultPoint, value); }
        }

        private decimal _wDefaultCommRate;
        public decimal wDefaultCommRate {
            get { return _wDefaultCommRate; }
            set { Set(() => wDefaultCommRate, ref _wDefaultCommRate, value); }
        }

        private ObservableCollection<GetSettleItemDrinkSetLstResult> _SettleItemDrinkSetLstResult;
        public ObservableCollection<GetSettleItemDrinkSetLstResult> SettleItemDrinkSetLstResult {
            get { return _SettleItemDrinkSetLstResult; }
            set { Set(() => SettleItemDrinkSetLstResult, ref _SettleItemDrinkSetLstResult, value); }
        }

        private GetSettleItemDrinkSetLstResult _CurSettleItemDrinkSetLstResult;
        public GetSettleItemDrinkSetLstResult CurSettleItemDrinkSetLstResult {
            get { return _CurSettleItemDrinkSetLstResult; }
            set { Set(() => CurSettleItemDrinkSetLstResult, ref _CurSettleItemDrinkSetLstResult, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowDropDownComp = true;
                    _UcCompanyVM.IsShowLocation = true;
                    _UcCompanyVM.IsShowCurrCode = true;
                    _UcCompanyVM.IsShowAllLocation = false;
                    _UcCompanyVM.IsShowAllCompany = false;
                }
                return _UcCompanyVM;
            }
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
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SETTLEITEMDRINKSETDTL;
            SetDtlTitleName(Lang.typeSETTLEITEMDRINKSETDTL_Core);

            SettleItemDrinkSetLstResult = new ObservableCollection<GetSettleItemDrinkSetLstResult>();

            base.Set_ViewModel();
        }

        public override void Preload() {
            var param = ((EditSettleItemDrinkSetMessage)ParamIn);
            IsNew = (param.bActionType == ActionType.INSERT);
            if (!IsNew) {
                UcCompanyVM.wIsEnabled = false;
                UcAgentCodeVM.wIsEnabled = false;

                CurSettleItemDrinkSetLstResult = ((GetSettleItemDrinkSetLstResult)param.bData);

                UcAgentCodeVM.wAgentCodeIn = ((GetSettleItemDrinkSetLstResult)param.bData).wAgentCodeIn;
                UcCompanyVM.wLocation = ((GetSettleItemDrinkSetLstResult)param.bData).wLocation;
                UcCompanyVM.wCompNo = ((GetSettleItemDrinkSetLstResult)param.bData).wCompNo;
                UcCompanyVM.wCurrCode = ((GetSettleItemDrinkSetLstResult)param.bData).wCurrCode;
                wDefaultPoint = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint;
                wDefaultCommRate = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate;
            }
            //LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (((EditSettleItemDrinkSetMessage)ParamIn).bActionType != ActionType.EDIT) {
                if (!SettleItemDrinkSetLstResult.Any()) {
                    ShowMessage(DialogType.Caution, Lang.txtMsgNoRecord);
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
            foreach (var item in SettleItemDrinkSetLstResult) {
                item.wUpdBy = base.UpdateUserRid ?? 0;
            }
            char _actionType = 'I';
            if (((EditSettleItemDrinkSetMessage)ParamIn).bActionType == ActionType.EDIT) {
                _actionType = 'U';
                CurSettleItemDrinkSetLstResult.wDefaultPoint = wDefaultPoint;
                CurSettleItemDrinkSetLstResult.wDefaultCommRate = wDefaultCommRate;
                SettleItemDrinkSetLstResult.Add(CurSettleItemDrinkSetLstResult);
            }
            SetProcessSettleItemDrinkSetRp _rtn = await _repository.SetProcessSettleItemDrinkSet(new SetProcessSettleItemDrinkSetRt { pData = SettleItemDrinkSetLstResult.ToArray(), bActionType = _actionType });
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void OnAddObjectCommand() {
            if (UcAgentCodeVM.AgentData == null) {
                ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
            } else {
                if (SettleItemDrinkSetLstResult.Where(w => w.wCompNo == UcCompanyVM.wCompNo && w.wAgentCodeIn == UcAgentCodeVM.wAgentCodeIn && w.wCurrCode == UcCompanyVM.wCurrCode).Any()) {
                    ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
                } else {
                    SettleItemDrinkSetLstResult.Add(new GetSettleItemDrinkSetLstResult {
                        wCompNo = UcCompanyVM.wCompNo,
                        wCompCName = UcCompanyVM.wCompCName,
                        wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                        wAgentCode_Display = UcAgentCodeVM.wAgentCode_DisPlay,
                        wCurrCode = UcCompanyVM.wCurrCode,
                        wDefaultPoint = wDefaultPoint,
                        wDefaultCommRate = wDefaultCommRate,
                        wIsDivestment = 'N',
                        wStatus = 'O'
                    });
                    RaisePropertyChanged("SettleItemDrinkSetLstResult");
                }
            }
        }

        private void DelData(object pRecord) {
            SettleItemDrinkSetLstResult.Remove((GetSettleItemDrinkSetLstResult)pRecord);
            RaisePropertyChanged("SettleItemDrinkSetLstResult");
        }
        #endregion
    }
}
