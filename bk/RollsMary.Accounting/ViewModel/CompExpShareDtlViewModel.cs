using GalaSoft.MvvmLight.Command;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Accounting.ViewModel {
    public class CompExpShareDtlViewModel : ViewModelBase {

        public override void Cleanup() {
            if (_UcCompanyVM != null) {
                _UcCompanyVM.PropertyChanged -= _UcCompanyVM_PropertyChanged;
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompExpShareDtlViewModel>(TypeKey);
        }

        #region properties

        IAccountingRepository __repository = new AccountingRepository();

        #endregion

        #region constructor

        public CompExpShareDtlViewModel() {

        }

        #endregion

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.COMPEXPSHAREDTL;
            SetDtlTitleName(Lang.typeCOMPEXPSHAREDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            if (CompanyGrp.wCompGrpName != wCompGrpName &&
                (CompanyGrp.wCompGrp != 0)) {
                CompanyGrp = CompanyGrpLst.FirstOrDefault();
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion

        #region getter and setter 

        private decimal? __ShareRate;

        public decimal? ShareRate {
            get { return __ShareRate; }
            set { Set(() => ShareRate, ref __ShareRate, value); }
        }


        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowComp = true;
                    _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.PropertyChanged += _UcCompanyVM_PropertyChanged;
                }
                return _UcCompanyVM;
            }
        }

        private UcDateViewModel _UcEffectiveVM;
        public UcDateViewModel UcEffectiveVM {
            get {
                if (_UcEffectiveVM == null) {
                    _UcEffectiveVM = new UcDateViewModel();
                    _UcEffectiveVM.IsShowYearMth = true;
                    _UcEffectiveVM.wYearMthText = Lang.wYearMthEffective;
                }
                return _UcEffectiveVM;
            }
            set {
                Set(() => UcEffectiveVM, ref _UcEffectiveVM, value);
            }
        }

        private UcDateViewModel _UcExpireVM;
        public UcDateViewModel UcExpireVM {
            get {
                if (_UcExpireVM == null) {
                    _UcExpireVM = new UcDateViewModel();
                    _UcExpireVM.IsShowYearMth = true;
                    _UcExpireVM.wYearMthText = Lang.wYearMthExpire;
                }
                return _UcExpireVM;
            }
            set {
                Set(() => UcExpireVM, ref _UcExpireVM, value);
            }
        }

        private ObservableCollection<GrpValuesModel> _CompanyGrpLst;
        public ObservableCollection<GrpValuesModel> CompanyGrpLst {
            get {
                return _CompanyGrpLst;
            }
            set {
                Set(() => CompanyGrpLst, ref _CompanyGrpLst, value);
            }
        }

        private GrpValuesModel _CompanyGrp;
        public GrpValuesModel CompanyGrp {
            get {
                return _CompanyGrp;
            }
            set {
                Set(() => CompanyGrp, ref _CompanyGrp, value);
                OnCompGrpChanged(value);
            }
        }


        private string _wCompGrpName;

        public string wCompGrpName {
            get { return _wCompGrpName; }
            set { Set(() => wCompGrpName, ref _wCompGrpName, value); }
        }

        private GetCompExpShare_ByRowIDResult __CompExpShareResult;
        public GetCompExpShare_ByRowIDResult CompExpShareResult {
            get { return __CompExpShareResult; }
            set { Set(() => CompExpShareResult, ref __CompExpShareResult, value); }
        }

        #endregion

        #region icommand

        private ICommand _CompGrpCommand;
        public ICommand CompGrpCommand {
            get {
                if (_CompGrpCommand == null) {
                    _CompGrpCommand = new RelayCommand<GrpValuesModel>(OnCompGrpChanged);
                }
                return _CompGrpCommand;
            }
        }

        #endregion

        #region private function

        private void _UcCompanyVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCompNo":
                    wCompGrpName = UcCompanyVM.SelectedCompany.wCName;
                    break;
                default:
                    break;
            }
        }

        private void OnCompGrpChanged(GrpValuesModel pData) {
            if (pData == null) {
                return;
            }
            if (pData.wCompGrp != 0) {
                wCompGrpName = pData.wCompGrpName;
            }
        }

        private async void LoadData() {
            if (ParamIn.bActionType == ActionType.INSERT) {
                PageActionType = ActionType.INSERT;
                CompExpShareResult = new GetCompExpShare_ByRowIDResult() {
                    RowID = -1
                };
                UcEffectiveVM.wYear = UcEffectiveVM.wMonth = null;
                UcExpireVM.wYear = UcExpireVM.wMonth = null;
                ShareRate = null;
            } else {
                if (ParamIn.bRowID > 0) {
                    GetCompExpShare_ByRowIDRp _c = await __repository.GetCompExpShare_ByRowIDAsync(new GetByRowIdRt() { RowID = ParamIn.bRowID });
                    if (_c.msg == "OK") {
                        CompExpShareResult = _c.wLst;
                        ShareRate = CompExpShareResult.wShareRate;
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                    }

                    UcCompanyVM.wCompNo = CompExpShareResult.wCompNo;
                    if (!string.IsNullOrEmpty(CompExpShareResult.wEffectYearMth) && CompExpShareResult.wEffectYearMth.Length == 6) {
                        UcEffectiveVM.wYearMth = CompExpShareResult.wEffectYearMth;
                    } else {
                        UcEffectiveVM.wYear = UcEffectiveVM.wMonth = null;
                    }

                    if (!string.IsNullOrEmpty(CompExpShareResult.wExpireYearMth) && CompExpShareResult.wExpireYearMth.Length == 6) {
                        UcExpireVM.wYearMth = CompExpShareResult.wExpireYearMth;
                    } else {
                        UcExpireVM.wYear = UcExpireVM.wMonth = null;
                    }

                }
                PageActionType = ActionType.EDIT;
                _UcCompanyVM.wIsEnabled = false;
            }

            GetCompExpGrpRp _u = await __repository.GetCompExpGrp();
            List<GrpValuesModel> _lst = new List<GrpValuesModel>();
            if (_u.msg == "OK") {
                _lst = _u.wLst.Select(s => new GrpValuesModel {
                    wCompGrp = s.RowID,
                    wCompGrpName = s.wGrpName,
                    wDiplayGrpName = s.RowID.ToString() + ", " + s.wGrpName
                }).ToList();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
            List<GrpValuesModel> _compGrpLst = new List<GrpValuesModel>();
            _compGrpLst.Add(new GrpValuesModel { wCompGrp = 0, wCompGrpName = "", wDiplayGrpName = Lang.global_btnAdd });
            _compGrpLst.AddRange(_lst);
            CompanyGrpLst = new ObservableCollection<GrpValuesModel>(_compGrpLst);
            if (__CompExpShareResult.wCompGrp == null || __CompExpShareResult.wCompNo == 0) {
                CompanyGrp = CompanyGrpLst.FirstOrDefault();
                wCompGrpName = _UcCompanyVM.SelectedCompany.wCName;
            } else {
                CompanyGrp = CompanyGrpLst.Where(s => s.wCompGrp == __CompExpShareResult.wCompGrp).FirstOrDefault();
            }
        }

        private async void SaveData() {
            __CompExpShareResult.wCompNo = _UcCompanyVM.wCompNo;
            __CompExpShareResult.wEffectYearMth = _UcEffectiveVM.wYearMth;
            __CompExpShareResult.wExpireYearMth = _UcExpireVM.wYearMth;
            __CompExpShareResult.wCompGrp = _CompanyGrp.wCompGrp;
            __CompExpShareResult.wGrpName = wCompGrpName;
            __CompExpShareResult.wUpdBy = base.UpdateUserRid ?? 0;
            __CompExpShareResult.wUpdDt = Utils.Now;
            __CompExpShareResult.wShareRate = ShareRate ?? 0;
            List<GetCompExpShare_ByRowIDResult> _compShareLst = new List<GetCompExpShare_ByRowIDResult> { __CompExpShareResult };
            OnlyMsgRp _u = await __repository.SetCompExpShare(_compShareLst, PageActionType == ActionType.INSERT ? 'I' : 'U');
            if (_u.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        #endregion
    }


}
