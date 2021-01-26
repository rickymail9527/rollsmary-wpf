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

        /* @20200125 - SUNERP-6508 OP#42456,月結加入額外支出 */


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

        private bool _IsNew;
        public bool IsNew { get { return _IsNew; } set { Set(() => IsNew, ref _IsNew, value); } }

        private string _wCurrCode;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }

        private decimal? _wAmount;
        public decimal? wAmount {
            get { return _wAmount; }
            set {
                Set(() => wAmount, ref _wAmount, value);
            }
        }

        private decimal? _wTotSetAmt;
        public decimal? wTotSetAmt {
            get { return _wTotSetAmt; }
            set {
                Set(() => wTotSetAmt, ref _wTotSetAmt, value);
            }
        }

        private ObservableCollection<GeteSettleTranAdditionalFeeResult> _AdditionalFeeResult;
        public ObservableCollection<GeteSettleTranAdditionalFeeResult> AdditionalFeeResult {
            get { return _AdditionalFeeResult; }
            set { Set(() => AdditionalFeeResult, ref _AdditionalFeeResult, value); }
        }

        private ObservableCollection<GeteSettleTranAdditionalFeeResult> _CurAdditionalFeeResult;
        public ObservableCollection<GeteSettleTranAdditionalFeeResult> CurAdditionalFeeResult {
            get { return _CurAdditionalFeeResult; }
            set { Set(() => CurAdditionalFeeResult, ref _CurAdditionalFeeResult, value); }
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

            AdditionalFeeResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>();

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {

            if ((ParamIn.bRowID < 1)) { //Create Mode
                if (!string.IsNullOrEmpty(UcDateVM.wYearMth) && !string.IsNullOrEmpty(UcAgentCodeVM.wAgentCodeIn) && !string.IsNullOrEmpty(wCurrCode)) {
                    OnAddAgentAccCommand();
                }
            }

            if (!AdditionalFeeResult.Any()) {
                ShowMessage(DialogType.Caution, Lang.txtMsgNoRecord);
                return false;
            } else { 
                foreach (var item in AdditionalFeeResult) {
                    if ((ParamIn.bRowID < 1)) { //Create Mode
                        if (CurAdditionalFeeResult != null && CurAdditionalFeeResult.Where(w => w.wAgentCodeIn == item.wAgentCodeIn && w.wYearMth == item.wYearMth && w.wCurrCode == item.wCurrCode).Any()) {
                            ShowMessage(DialogType.Caution, Lang.global_msgRecordExist + " : " + item.wAgentCode_Display);
                            return false;
                        }
                    }

                    if (string.IsNullOrEmpty(item.wAgentCodeIn) || string.IsNullOrEmpty(item.wYearMth) || string.IsNullOrEmpty(item.wCurrCode)) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInfoInputMissing);
                        return false;
                    }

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

            SetProcesseSettleTranAdditionalFeeRt _rt = new SetProcesseSettleTranAdditionalFeeRt();
            if ((ParamIn.bRowID < 1)) {

                foreach (var item in AdditionalFeeResult) {
                    item.wUpdBy = base.UpdateUserRid ?? 0;
                    item.wAmount = (item.wAmount * (decimal)10000) ?? 0;
                    item.wTotSetAmt = (item.wTotSetAmt * (decimal)10000) ?? 0;
                }

                _rt.pActionType = "SET_RECORD";
                _rt.pJsonData = Newtonsoft.Json.JsonConvert.SerializeObject(AdditionalFeeResult.ToList());

            } else {
                GeteSettleTranAdditionalFeeResult _data = new GeteSettleTranAdditionalFeeResult();
                _data.RowID = ParamIn.bRowID;
                _data.wYearMth = UcDateVM.wYearMth;
                _data.wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn;
                _data.wAgentCode_Display = UcAgentCodeVM.wAgentCode_DisPlay;
                _data.wCurrCode = wCurrCode ?? "";
                _data.wAmount = (wAmount*(decimal)10000) ?? 0;
                _data.wTotSetAmt = (wTotSetAmt * (decimal)10000) ?? 0;
                _data.wUpdDt = System.DateTime.Now;
                _data.wUpdBy = base.UpdateUserRid ?? 0;

                _rt.pActionType = "UPDATE_RECORD";
                _rt.pJsonData = Newtonsoft.Json.JsonConvert.SerializeObject(_data);
            }

            SetProcesseSettleTranAdditionalFeeRp _rtn = await _repository.SetProcesseSettleTranAdditionalFee(_rt);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else if (_rtn.msg == "Duplicate Record") {
                ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
            } else if (_rtn.msg == "Record Not Found") {
                ShowMessage(DialogType.Information, Lang.global_msgFail);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }

        }

        private void OnAddAgentAccCommand() {
          
                if (UcAgentCodeVM.AgentData == null) {
                    ShowMessage(DialogType.Information, Lang.txtMsgNoRecord);
                } else {
                    if (AdditionalFeeResult.Where(w => w.wAgentCodeIn == UcAgentCodeVM.wAgentCodeIn && w.wYearMth == UcDateVM.wYearMth && w.wCurrCode == wCurrCode).Any()) {
                        ShowMessage(DialogType.Information, Lang.global_msgRecordExist);
                    } else {
                        AdditionalFeeResult.Add(new GeteSettleTranAdditionalFeeResult {
                            wYearMth = UcDateVM.wYearMth,
                            wAgentCodeIn = UcAgentCodeVM.wAgentCodeIn,
                            wAgentCode_Display = UcAgentCodeVM.wAgentCode_DisPlay,
                            wCurrCode = wCurrCode ?? "",
                            wAmount = wAmount ?? 0,
                            wTotSetAmt = wTotSetAmt ?? 0,
                            wUpdDt = System.DateTime.Now
                        }); 
                        RaisePropertyChanged("AdditionalFeeResult");
                    }
                }
        
        }

        private void DelData(object pRecord) {
            AdditionalFeeResult.Remove((GeteSettleTranAdditionalFeeResult)pRecord);
            RaisePropertyChanged("AdditionalFeeResult");
        }

        private async void LoadData() {
            IsNew = (ParamIn.bActionType == ActionType.INSERT);

            if (ParamIn.bRowID >= 1) {
                try {
                    GeteSettleTranAdditionalFeeRt _rt = new GeteSettleTranAdditionalFeeRt();
                    _rt.pRowID = ParamIn.bRowID;
                    _rt.pTop = 1;
                    _rt.bPageNum = 1;
                    _rt.bPageSize = int.MaxValue;
                    GeteSettleTranAdditionalFeeRp _c = await _repository.GeteSettleTranAdditionalFee(_rt);
                    if (_c.msg == "OK") {
                        if (_c.wRecordCount > 0) {
                            AdditionalFeeResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>(_c.wLst);
                            CurAdditionalFeeResult = new ObservableCollection<GeteSettleTranAdditionalFeeResult>(_c.wLst);

                            if (ParamIn.bRowID >= 1) {
                                var _data = AdditionalFeeResult.FirstOrDefault();
                                UcDateVM.wYearMth = _data.wYearMth;
                                UcAgentCodeVM.wAgentCodeIn = _data.wAgentCodeIn;
                                UcAgentCodeVM.wAgentCode_DisPlay = _data.wAgentCode_Display;
                                wCurrCode = _data.wCurrCode;
                                wAmount = _data.wAmount / (decimal)10000;
                                wTotSetAmt = _data.wTotSetAmt / (decimal)10000;
                            }


                            RaisePropertyChanged("AdditionalFeeResult");
                            RaisePropertyChanged("CurAdditionalFeeResult");
                            RaisePropertyChanged("UcDateVM");
                            RaisePropertyChanged("UcAgentCodeVM");
                            RaisePropertyChanged("wCurrCode");
                            RaisePropertyChanged("wAmount");
                            RaisePropertyChanged("wTotSetAmt");
                        }
                    }
                } catch (System.Exception) {
                    throw;
                }

            }
        }
        #endregion
    }
}
