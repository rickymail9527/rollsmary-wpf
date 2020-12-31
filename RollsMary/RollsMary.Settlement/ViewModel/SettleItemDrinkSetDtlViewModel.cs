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

        private long  _wRefRowID_C;
        public long wRefRowID_C {
            get { return _wRefRowID_C; }
            set { Set(() => wRefRowID_C, ref _wRefRowID_C, value); }
        }

        private long _wRefRowID_S;
        public long wRefRowID_S {
            get { return _wRefRowID_S; }
            set { Set(() => wRefRowID_S, ref _wRefRowID_S, value); }
        }

        private long _wRefRowID_I;
        public long wRefRowID_I {
            get { return _wRefRowID_I; }
            set { Set(() => wRefRowID_I, ref _wRefRowID_I, value); }
        }

        private long _wRefRowID_CI;
        public long wRefRowID_CI {
            get { return _wRefRowID_CI; }
            set { Set(() => wRefRowID_CI, ref _wRefRowID_CI, value); }
        }

        private long _wRefRowID_MI;
        public long wRefRowID_MI {
            get { return _wRefRowID_MI; }
            set { Set(() => wRefRowID_MI, ref _wRefRowID_MI, value); }
        }

        private decimal _wDefaultPoint_C;
        public decimal wDefaultPoint_C {
            get { return _wDefaultPoint_C; }
            set { Set(() => wDefaultPoint_C, ref _wDefaultPoint_C, value); }
        }

        private decimal _wDefaultPoint_S;
        public decimal wDefaultPoint_S {
            get { return _wDefaultPoint_S; }
            set { Set(() => wDefaultPoint_S, ref _wDefaultPoint_S, value); }
        }

        private decimal _wDefaultPoint_I;
        public decimal wDefaultPoint_I {
            get { return _wDefaultPoint_I; }
            set { Set(() => wDefaultPoint_I, ref _wDefaultPoint_I, value); }
        }

        private decimal _wDefaultPoint_CI;
        public decimal wDefaultPoint_CI {
            get { return _wDefaultPoint_CI; }
            set { Set(() => wDefaultPoint_CI, ref _wDefaultPoint_CI, value); }
        }

        private decimal _wDefaultPoint_MI;
        public decimal wDefaultPoint_MI {
            get { return _wDefaultPoint_MI; }
            set { Set(() => wDefaultPoint_MI, ref _wDefaultPoint_MI, value); }
        }        

        private decimal _wDefaultCommRate_C;
        public decimal wDefaultCommRate_C {
            get { return _wDefaultCommRate_C; }
            set { Set(() => wDefaultCommRate_C, ref _wDefaultCommRate_C, value); }
        }

        private decimal _wDefaultCommRate_S;
        public decimal wDefaultCommRate_S {
            get { return _wDefaultCommRate_S; }
            set { Set(() => wDefaultCommRate_S, ref _wDefaultCommRate_S, value); }
        }

        private decimal _wDefaultCommRate_I;
        public decimal wDefaultCommRate_I {
            get { return _wDefaultCommRate_I; }
            set { Set(() => wDefaultCommRate_I, ref _wDefaultCommRate_I, value); }
        }

        private decimal _wDefaultCommRate_CI;
        public decimal wDefaultCommRate_CI {
            get { return _wDefaultCommRate_CI; }
            set { Set(() => wDefaultCommRate_CI, ref _wDefaultCommRate_CI, value); }
        }

        private decimal _wDefaultCommRate_MI;
        public decimal wDefaultCommRate_MI {
            get { return _wDefaultCommRate_MI; }
            set { Set(() => wDefaultCommRate_MI, ref _wDefaultCommRate_MI, value); }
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
                UcCompanyVM.wCompNo = ((GetSettleItemDrinkSetLstResult)param.bData).wCompNo ?? 0;
                UcCompanyVM.wCurrCode = ((GetSettleItemDrinkSetLstResult)param.bData).wCurrCode;

                wRefRowID_C = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_C ?? 0;
                wDefaultPoint_C = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_C ?? 0;
                wDefaultCommRate_C = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_C ?? 0;

                wRefRowID_S = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_S ?? 0;
                wDefaultPoint_S = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_S ?? 0;
                wDefaultCommRate_S = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_S ?? 0;

                wRefRowID_I = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_I ?? 0;
                wDefaultPoint_I = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_I ?? 0;
                wDefaultCommRate_I = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_I ?? 0;

                wRefRowID_CI = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_CI ?? 0;
                wDefaultPoint_CI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_CI ?? 0;
                wDefaultCommRate_CI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_CI ?? 0;

                wRefRowID_MI = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_MI ?? 0;
                wDefaultPoint_MI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_MI ?? 0;
                wDefaultCommRate_MI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_MI ?? 0;
            } else {

                wRefRowID_C = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_C ?? 0;
                wDefaultPoint_C = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_C ?? 0;
                wDefaultCommRate_C = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_C ?? 0;

                wRefRowID_S = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_S ?? 0;
                wDefaultPoint_S = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_S ?? 0;
                wDefaultCommRate_S = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_S ?? 0;

                wRefRowID_I = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_I ?? 0;
                wDefaultPoint_I = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_I ?? 0;
                wDefaultCommRate_I = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_I ?? 0;

                wRefRowID_CI = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_CI ?? 0;
                wDefaultPoint_CI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_CI ?? 0;
                wDefaultCommRate_CI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_CI ?? 0;

                wRefRowID_MI = ((GetSettleItemDrinkSetLstResult)param.bData).wRefRowID_MI ?? 0;
                wDefaultPoint_MI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultPoint_MI ?? 0;
                wDefaultCommRate_MI = ((GetSettleItemDrinkSetLstResult)param.bData).wDefaultCommRate_MI ?? 0;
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
                CurSettleItemDrinkSetLstResult.wRefRowID_C = wRefRowID_C;
                CurSettleItemDrinkSetLstResult.wDefaultPoint_C = wDefaultPoint_C;
                CurSettleItemDrinkSetLstResult.wDefaultCommRate_C = wDefaultCommRate_C;

                CurSettleItemDrinkSetLstResult.wRefRowID_S = wRefRowID_S;
                CurSettleItemDrinkSetLstResult.wDefaultPoint_S = wDefaultPoint_S;
                CurSettleItemDrinkSetLstResult.wDefaultCommRate_S = wDefaultCommRate_S;

                CurSettleItemDrinkSetLstResult.wRefRowID_I = wRefRowID_I;
                CurSettleItemDrinkSetLstResult.wDefaultPoint_I = wDefaultPoint_I;
                CurSettleItemDrinkSetLstResult.wDefaultCommRate_I = wDefaultCommRate_I;

                CurSettleItemDrinkSetLstResult.wRefRowID_CI = wRefRowID_CI;
                CurSettleItemDrinkSetLstResult.wDefaultPoint_CI = wDefaultPoint_CI;
                CurSettleItemDrinkSetLstResult.wDefaultCommRate_CI = wDefaultCommRate_CI;

                CurSettleItemDrinkSetLstResult.wRefRowID_MI = wRefRowID_MI;
                CurSettleItemDrinkSetLstResult.wDefaultPoint_MI = wDefaultPoint_MI;
                CurSettleItemDrinkSetLstResult.wDefaultCommRate_MI = wDefaultCommRate_MI;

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
                        wRefRowID_C = wRefRowID_C,
                        wDefaultPoint_C = wDefaultPoint_C,
                        wDefaultCommRate_C = wDefaultCommRate_C,
                        wRefRowID_S = wRefRowID_S,
                        wDefaultPoint_S = wDefaultPoint_S,
                        wDefaultCommRate_S = wDefaultCommRate_S,
                        wRefRowID_I = wRefRowID_I,
                        wDefaultPoint_I = wDefaultPoint_I,
                        wDefaultCommRate_I = wDefaultCommRate_I,
                        wRefRowID_CI = wRefRowID_CI,
                        wDefaultPoint_CI = wDefaultPoint_CI,
                        wDefaultCommRate_CI = wDefaultCommRate_CI,
                        wRefRowID_MI = wRefRowID_MI,
                        wDefaultPoint_MI = wDefaultPoint_MI,
                        wDefaultCommRate_MI = wDefaultCommRate_MI,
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
