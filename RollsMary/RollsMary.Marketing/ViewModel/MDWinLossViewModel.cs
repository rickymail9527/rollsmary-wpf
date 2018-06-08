using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;


namespace RollsMary.Marketing.ViewModel {
    public class MDWinLossViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            if (UcPhotoVM1 != null) {
                UcPhotoVM1.ClearPhoto();
            }
            if (UcPhotoVM2 != null) {
                UcPhotoVM2.ClearPhoto();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDWinLossViewModel>(TypeKey);
        }

        #region private properties
        private IMarketingRepository _repository = new MarketingRepository();
        private int _StartYear = DateTime.Now.Year;


        #endregion
        //public MDWinLossViewModel(Service.MarketingRepository pRepository) {
        //    _repository = pRepository;
        //    ShowDtl_Command = new RelayCommand<object>((param) => Show_Detail(param as string));
        //}
        //public RelayCommand<object> ShowDtl_Command { get; private set; }

        private ICommand _ShowDtl_Command;
        public ICommand ShowDtl_Command {
            get {
                if (_ShowDtl_Command == null) {
                    _ShowDtl_Command = new RelayCommand<object>((param) => Show_Detail(param as string));
                }
                return _ShowDtl_Command;
            }
        }

        private SearchPanelViewModel _spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    //Agent
                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CheckBox1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pCheckBox_Text = Lang.txtWithDownLv });

                    //SetInitSearchPanel();

                }
                return _spvm;
            }
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDWINLOSS;
            ModuleTitle = Lang.typeMDWINLOSS_Core;
            TitleName = Lang.typeMDWINLOSS_Core;
            base.Set_ViewModel();
        }

        #region Get & setter
        //private UcAgentViewModel _UcAgentVM;
        //public UcAgentViewModel UcAgentVM {
        //    get {
        //        if (_UcAgentVM == null) {
        //            _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
        //            _UcAgentVM.PropertyChanged += UcAgentVM_PropertyChanged;
        //        }
        //        return _UcAgentVM;
        //    }

        //}

        private GetMDWinLossInfoResult _GetMDWinLossInfoResult;
        public GetMDWinLossInfoResult GetMDWinLossInfoResult {
            get {
                return _GetMDWinLossInfoResult;
            }

            set {
                Set(() => GetMDWinLossInfoResult, ref _GetMDWinLossInfoResult, value);
                //if (GetMDWinLossInfoResult != null) {
                //    wOutstanding_SUM_All = GetMDWinLossInfoResult.wOutstanding_SUM ?? 0 + GetMDWinLossInfoResult.wULOutstanding_SUM ?? 0;
                //    wOutstanding_SUM_All_N = GetMDWinLossInfoResult.wOutstanding_SUM_N ?? 0 + GetMDWinLossInfoResult.wULOutstanding_SUM_N ?? 0;
                //}
            }
        }

        private List<GetMDWinLossMthDtlResult> _GetMDWinLossMthDtlResult;
        public List<GetMDWinLossMthDtlResult> GetMDWinLossMthDtlResult {
            get {
                return _GetMDWinLossMthDtlResult;
            }

            set {
                Set(() => GetMDWinLossMthDtlResult, ref _GetMDWinLossMthDtlResult, value);
            }
        }

        private GetMDAgentCredit_AgentCodeInResult _GetMDAgentCredit_AgentCodeInResult;
        public GetMDAgentCredit_AgentCodeInResult GetMDAgentCredit_AgentCodeInResult {
            get {
                return _GetMDAgentCredit_AgentCodeInResult;
            }

            set { Set(() => GetMDAgentCredit_AgentCodeInResult, ref _GetMDAgentCredit_AgentCodeInResult, value); }
        }

        private ObservableCollection<GetMDAgentCredit_AgentCodeInResult> _MDAgentCredit_AgentCodeInResult;
        public ObservableCollection<GetMDAgentCredit_AgentCodeInResult> MDAgentCredit_AgentCodeInResult {
            get { return _MDAgentCredit_AgentCodeInResult; }
            set {
                Set(() => MDAgentCredit_AgentCodeInResult, ref _MDAgentCredit_AgentCodeInResult, value);
            }
        }

        private decimal _wOutstanding_SUM_All = 0;
        public decimal wOutstanding_SUM_All {
            get {
                return _wOutstanding_SUM_All;
            }

            set { Set(() => wOutstanding_SUM_All, ref _wOutstanding_SUM_All, value); }
        }

        private decimal _wOutstanding_SUM_All_N = 0;
        public decimal wOutstanding_SUM_All_N {
            get {
                return _wOutstanding_SUM_All_N;
            }

            set { Set(() => wOutstanding_SUM_All_N, ref _wOutstanding_SUM_All_N, value); }
        }


        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "PageNum"
                || e.PropertyName == "PageSize"
                || e.PropertyName == "SortParam") {
                if (SearchStr_Org != _spvm.GetSearchStr()) {
                    Run_Base_Command(CommandLst.SearchCommand);
                } else {
                    LoadCreditResult();
                }
            }
        }

        private List<MthWinLossList> _MthWinLossList_Info;
        public List<MthWinLossList> MthWinLossList_Info {
            get {
                return _MthWinLossList_Info;
            }

            set { Set(() => MthWinLossList_Info, ref _MthWinLossList_Info, value); }
        }

        private List<MthWinLossList> _MthWinLossList_A;
        public List<MthWinLossList> MthWinLossList_A {
            get {
                return _MthWinLossList_A;
            }

            set { Set(() => MthWinLossList_A, ref _MthWinLossList_A, value); }
        }

        private List<MthWinLossList> _MthWinLossList_B;
        public List<MthWinLossList> MthWinLossList_B {
            get {
                return _MthWinLossList_B;
            }

            set { Set(() => MthWinLossList_B, ref _MthWinLossList_B, value); }
        }

        private List<MthWinLossList> _MthWinLossList_Y;
        public List<MthWinLossList> MthWinLossList_Y {
            get {
                return _MthWinLossList_Y;
            }

            set { Set(() => MthWinLossList_Y, ref _MthWinLossList_Y, value); }
        }

        private List<MthWinLossList> _MthWinLossList_F;
        public List<MthWinLossList> MthWinLossList_F {
            get {
                return _MthWinLossList_F;
            }

            set { Set(() => MthWinLossList_F, ref _MthWinLossList_F, value); }
        }

        private UcPhotoViewModel _ucPhotoVM1;

        public UcPhotoViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcPhotoViewModel(Lang.txtAgentPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.ID.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.isVisReadOnly = Visibility.Visible;

                }
                return _ucPhotoVM1;
            }
        }

        private UcPhotoViewModel _ucPhotoVM2;

        public UcPhotoViewModel UcPhotoVM2 {
            get {
                if (_ucPhotoVM2 == null) {
                    _ucPhotoVM2 = new UcPhotoViewModel(Lang.txtBossPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM2.borderThickness = 0;
                    _ucPhotoVM2.isVisReadOnly = Visibility.Visible;

                }
                return _ucPhotoVM2;
            }
        }

        private bool _IsEnabledUcPhotoVM1 = false;
        public bool IsEnabledUcPhotoVM1 {
            get { return _IsEnabledUcPhotoVM1; }
            set { Set(() => IsEnabledUcPhotoVM1, ref _IsEnabledUcPhotoVM1, value); }
        }

        private bool _IsEnabledUcPhotoVM2 = false;
        public bool IsEnabledUcPhotoVM2 {
            get { return _IsEnabledUcPhotoVM2; }
            set { Set(() => IsEnabledUcPhotoVM2, ref _IsEnabledUcPhotoVM2, value); }
        }
        private bool __IsShowCreditResult = true;
        public bool IsShowCreditResult { get { return __IsShowCreditResult; } set { Set(() => IsShowCreditResult, ref __IsShowCreditResult, value); } }

        private bool __IsShowMthData = true;
        public bool IsShowMthData { get { return __IsShowMthData; } set { Set(() => IsShowMthData, ref __IsShowMthData, value); } }

        private bool __isBusy3 = false;
        public bool IsBusy3 {
            get {
                return __isBusy3;
            }
            set {
                Set(() => IsBusy3, ref __isBusy3, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        //private bool _IsDownLv = false;
        //public bool IsDownLv { get { return _IsDownLv; } set { Set(() => IsDownLv, ref _IsDownLv, value); } }
        #endregion

        public override void Preload() {



            base.Preload();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            if (_spvm.UcAgentCodeVM.AgentData != null) {
                LoadAgentInfo();
                LoadCreditResult();
                LoadWinLossDtl();
                _UcPagerVM.PageNum = 1;
                base.Run_SearchCommand();
            } else {
                ShowMessage(DialogType.Caution, Lang.msgRptNeedAgentCd);
            }
        }


        private void UcAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wAgentCodeIn":
                    //LoadAgentInfo();
                    //LoadCreditResult();
                    break;
            }
        }

        private async void LoadAgentInfo() {
            IsBusy = true;
            try {
                GetMDWinLossInfoRt _rt = new GetMDWinLossInfoRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn,
                    pShowSubLevel = _spvm.wCheckBox1
                };

                GetMDWinLossInfoRp _MDInfo = await _repository.GetMDWinLossInfoAsync(_rt);


                if (_MDInfo.wRecordCount > 0) {
                    GetMDWinLossInfoResult = _MDInfo.wLst.FirstOrDefault();
                    _StartYear = Convert.ToDateTime(GetMDWinLossInfoResult.wCreateDate.ToString()).Year;
                    UcPhotoVM1.wRefRID = Convert.ToInt64(GetMDWinLossInfoResult.wAgentCodeIn);
                    if (GetMDWinLossInfoResult.wMDBossCodeIn != null) {
                        UcPhotoVM2.wRefRID = Convert.ToInt64(GetMDWinLossInfoResult.wMDBossCodeIn);
                    } else {

                        UcPhotoVM2.ClearPhoto();
                    }

                    wOutstanding_SUM_All = (GetMDWinLossInfoResult.wOutstanding_SUM + GetMDWinLossInfoResult.wULOutstanding_SUM) ?? 0;
                    wOutstanding_SUM_All_N = (GetMDWinLossInfoResult.wOutstanding_SUM_N + GetMDWinLossInfoResult.wULOutstanding_SUM_N) ?? 0;

                    //LoadWinLossDtl();

                } else {
                    GetMDWinLossInfoResult = null;
                    UcPhotoVM1.ClearPhoto();
                    UcPhotoVM2.ClearPhoto();
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadWinLossDtl() {

            int _EndYear = DateTime.Now.Year;
            IsBusy3 = true;
            try {
                GetMDWinLossInfoRt _rt = new GetMDWinLossInfoRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn,
                    pShowSubLevel = _spvm.wCheckBox1,
                };

                GetMDWinLossMthDtlRp _MDDtl = await _repository.GetMDWinLossMthDtlAsync(_rt);

                List<MthWinLossList> curMthWinLossList_Info = new List<MthWinLossList>();
                List<MthWinLossList> curMthWinLossList_A = new List<MthWinLossList>();
                List<MthWinLossList> curMthWinLossList_B = new List<MthWinLossList>();
                List<MthWinLossList> curMthWinLossList_Y = new List<MthWinLossList>();
                List<MthWinLossList> curMthWinLossList_F = new List<MthWinLossList>();

                if (_MDDtl.wRecordCount > 0) {
                    while (_EndYear >= _StartYear) {

                        curMthWinLossList_Info.Add(new MthWinLossList {

                            MthWinLossDtlList = setMthDtlItem(_MDDtl.wLst.ToList(), _EndYear, "I")

                        });

                        curMthWinLossList_A.Add(new MthWinLossList {

                            MthWinLossDtlList = setMthDtlItem(_MDDtl.wLst.ToList(), _EndYear, "A")


                        });


                        curMthWinLossList_B.Add(new MthWinLossList {

                            MthWinLossDtlList = setMthDtlItem(_MDDtl.wLst.ToList(), _EndYear, "B")

                        });

                        curMthWinLossList_Y.Add(new MthWinLossList {

                            MthWinLossDtlList = setMthDtlItem(_MDDtl.wLst.ToList(), _EndYear, "Y")

                        });

                        curMthWinLossList_F.Add(new MthWinLossList {

                            MthWinLossDtlList = setMthDtlItem(_MDDtl.wLst.ToList(), _EndYear, "F")

                        });

                        _EndYear--;

                    }

                    MthWinLossList_Info = curMthWinLossList_Info;
                    MthWinLossList_A = curMthWinLossList_A;
                    MthWinLossList_B = curMthWinLossList_B;
                    MthWinLossList_Y = curMthWinLossList_Y;
                    MthWinLossList_F = curMthWinLossList_F;

                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            } finally {
                IsBusy3 = false;
            }
        }


        private List<MthWinLossDtl> setMthDtlItem(List<GetMDWinLossMthDtlResult> pRst, int pYear, string pShowtype) {
            List<MthWinLossDtl> _rtn = new List<MthWinLossDtl>();

            if (pShowtype == "I") {
                _rtn.Add(new MthWinLossDtl() {
                    wMonth = pYear.ToString(),
                    wColumnColor = GetShowTypeColumnColor(pShowtype),
                    wInfoGridTxtColor = "White",
                    wTextWeight = "Bold",
                    wPlaceCnt = Lang.txtPlaceCnt,
                    wMaxCustCapital = Lang.txtMaxCustCapital,
                    wExpireDue = Lang.txtOverDue,
                    wReturnM = Lang.global_CashReturnM,
                    wValueAlign = "Center"


                });
            } else {
                _rtn.Add(new MthWinLossDtl() {
                    wMonth = pYear.ToString(),
                    wColumnColor = GetShowTypeColumnColor(pShowtype),
                    wMthTextColor = "White",
                    wInfoGridTxtColor = "White",
                    wTextWeight = "Bold",
                    wRolling = Lang.wRolling,
                    wWinLoss = Lang.wWinLoss,
                    wWinLossPercert = Lang.global_WinLossPercertage,
                    wTxtColorRolling = "White",
                    wTxtColorWinLoss = "White",
                    wTxtColorWinLossPercert = "White",
                    wValueAlign = "Center"


                });
            }

            try {
                for (int i = 0; i < 13; i++) {

                    string YearMth_Text = String.Format("{0}{1}", pYear, getMthText(i + 1));
                    List<GetMDWinLossMthDtlResult> _Lst = pRst.Where(x => x.wYearMth.Equals(YearMth_Text) && x.wShowType.Equals(pShowtype)).ToList();

                    if (i < 12) {
                        if (pShowtype == "I") {
                            var PlaceCnt = _Lst.Where(x => x.wAmountType.Equals("PlaceCnt")).FirstOrDefault();
                            var MaxCustCapital = _Lst.Where(x => x.wAmountType.Equals("MaxCustCapital")).FirstOrDefault();
                            var ExpireDue = _Lst.Where(x => x.wAmountType.Equals("ExpireDue")).FirstOrDefault();
                            var ReturnM = _Lst.Where(x => x.wAmountType.Equals("ReturnM")).FirstOrDefault();

                            _rtn.Add(new MthWinLossDtl() {
                                wMonth = String.Format("{0}{1}", i + 1, Lang.global_txtMonth),
                                wPlaceCnt = FormatDtlAmountDisplay("PlaceCnt", PlaceCnt == null ? 0 : PlaceCnt.wValue ?? 0),
                                wMaxCustCapital = FormatDtlAmountDisplay("MaxCustCapital", MaxCustCapital == null ? 0 : MaxCustCapital.wValue ?? 0),
                                wExpireDue = FormatDtlAmountDisplay("ExpireDue", ExpireDue == null ? 0 : ExpireDue.wValue ?? 0),
                                wReturnM = FormatDtlAmountDisplay("ReturnM", ReturnM == null ? 0 : ReturnM.wValue ?? 0),
                                wColumnColor = i == 0 || i % 2 == 0 ? GetShowTypeRowColor(pShowtype) : "White",
                                wMthTextColor = "Black",
                                wTextWeight = "Normal",
                                wValueAlign = "Right",
                                wInfoGridTxtColor = "Black"

                            });
                        } else {
                            decimal Rolling = _Lst.Where(x => x.wAmountType.Equals("Rolling")).FirstOrDefault() == null ? 0 : _Lst.Where(x => x.wAmountType.Equals("Rolling")).FirstOrDefault().wValue ?? 0;
                            decimal WinLoss = _Lst.Where(x => x.wAmountType.Equals("WinLoss")).FirstOrDefault() == null ? 0 : _Lst.Where(x => x.wAmountType.Equals("WinLoss")).FirstOrDefault().wValue ?? 0;
                            string WinLossPercert = Rolling != 0 && WinLoss != 0 ? FormatDtlAmountDisplay("WinLossPercert", (WinLoss / Rolling) * -100) : "-";

                            _rtn.Add(new MthWinLossDtl() {
                                wMonth = String.Format("{0}{1}", i + 1, Lang.global_txtMonth),
                                wRolling = FormatDtlAmountDisplay("Rolling", Rolling),
                                wWinLoss = FormatDtlAmountDisplay("WinLoss", WinLoss),
                                wWinLossPercert = WinLossPercert,
                                wColumnColor = GetShowTypeRowColor(pShowtype),
                                wMthTextColor = "Black",
                                wTextWeight = "Normal",
                                wValueAlign = "Right",
                                wTxtColorWinLoss = GetValueTextColor(WinLoss),
                                wTxtColorWinLossPercert = GetValueTextColor(WinLossPercert == "-" ? 0 : (WinLoss / Rolling) * -100),
                                wTxtColorRolling = "Black"
                            });
                        }
                    } else {
                        if (pShowtype == "I") {

                            decimal TotalReturnM = Convert.ToDecimal(pRst.Where(x => x.wShowType.Equals(pShowtype) && x.wAmountType.Equals("ReturnM")
                                   && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                            decimal TotalExpireDue = Convert.ToDecimal(pRst.Where(x => x.wShowType.Equals(pShowtype) && x.wAmountType.Equals("ExpireDue")
                                        && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                            decimal TotalPlaceCnt = Convert.ToDecimal(pRst.Where(x => x.wShowType.Equals(pShowtype) && x.wAmountType.Equals("PlaceCnt")
                                        && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                            decimal TotalMaxCustCapital = Convert.ToDecimal(pRst.Where(x => x.wShowType.Equals(pShowtype) && x.wAmountType.Equals("MaxCustCapital")
                                        && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Max(x => x.wValue));

                            _rtn.Add(new MthWinLossDtl() {
                                wMonth = Lang.global_AnnualResults,
                                wPlaceCnt = FormatDtlAmountDisplay("PlaceCnt", TotalPlaceCnt),
                                wMaxCustCapital = FormatDtlAmountDisplay("MaxCustCapital", TotalMaxCustCapital),
                                wExpireDue = FormatDtlAmountDisplay("ExpireDue", TotalExpireDue),
                                wReturnM = FormatDtlAmountDisplay("ReturnM", TotalReturnM),
                                wColumnColor = GetShowTypeRowColor(pShowtype),
                                wMthTextColor = "Black",
                                wTextWeight = "Bold",
                                wValueAlign = "Right",
                                wInfoGridTxtColor = "Black"

                            });
                        } else {

                            decimal TotalRolling = Convert.ToDecimal(pRst.Where(x => x.wShowType.Equals(pShowtype) && x.wAmountType.Equals("Rolling")
                                     && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                            decimal TotalWinLoss = Convert.ToDecimal(pRst.Where(x => x.wShowType.Equals(pShowtype) && x.wAmountType.Equals("WinLoss")
                                        && x.wYearMth.Substring(0, 4).Equals(pYear.ToString())).Sum(x => x.wValue));
                            string WinLossPercert = TotalRolling != 0 && TotalWinLoss != 0 ? FormatDtlAmountDisplay("WinLossPercert", (TotalWinLoss / TotalRolling) * -100) : "-";

                            _rtn.Add(new MthWinLossDtl() {
                                wMonth = Lang.global_AnnualResults,
                                wRolling = FormatDtlAmountDisplay("Rolling", TotalRolling),
                                wWinLoss = FormatDtlAmountDisplay("WinLoss", TotalWinLoss),
                                wWinLossPercert = WinLossPercert,
                                wColumnColor = GetShowTypeRowColor(pShowtype),
                                wMthTextColor = GetShowTypeTextColor(pShowtype),
                                wTextWeight = "Bold",
                                wValueAlign = "Right",
                                wTxtColorWinLoss = GetValueTextColor(TotalWinLoss),
                                wTxtColorWinLossPercert = GetValueTextColor(WinLossPercert == "-" ? 0 : (TotalWinLoss / TotalRolling) * -100),
                                wTxtColorRolling = "Black"


                            });
                        }


                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);
            }

            return _rtn;

        }

        private string GetShowTypeTextColor(string pShowType) {
            string _color = "Black";
            switch (pShowType) {
                case "A":
                    _color = "#cc00cc";
                    break;
                case "B":
                    _color = "#0070c0";
                    break;
                case "Y":
                    _color = "#00b050";
                    break;
                case "F":
                    _color = "#974706";
                    break;
            }

            return _color;
        }

        private string GetShowTypeColumnColor(string pShowType) {
            string _color = "Black";
            switch (pShowType) {
                case "A":
                    _color = "#8064a2";
                    break;
                case "B":
                    _color = "#4f81bd";
                    break;
                case "Y":
                    _color = "#9bbb59";
                    break;
                case "F":
                    _color = "#f79646";
                    break;
            }

            return _color;
        }

        private string GetShowTypeRowColor(string pShowType) {
            string _color = "White";
            switch (pShowType) {
                case "I":
                    _color = "#eeece1";
                    break;
                case "A":
                    _color = "#e4dfec";
                    break;
                case "B":
                    _color = "#dce6f1";
                    break;
                case "Y":
                    _color = "#ebf1de";
                    break;
                case "F":
                    _color = "#fde9d9";
                    break;
            }

            return _color;
        }

        private string getMthText(int pMth) {
            string result = pMth.ToString();

            if (result.Length == 1) return String.Format("{0}{1}", 0, result);

            return result;
        }

        private string GetValueTextColor(decimal pValue) {

            string _color = pValue < 0 ? "Red" : "Black";
            return _color;

        }

        private string FormatDtlAmountDisplay(string pAmountType, decimal pValue) {
            if (pValue != 0) {
                switch (pAmountType) {
                    case "Rolling":
                    case "WinLoss":
                    case "ReturnM":
                        return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        break;
                    case "PlaceCnt":
                    case "ExpireDue":
                        return pValue.ToString(ConstantString.STR_AMT_FORMAT_PART_NOPOINT);
                        break;
                    case "MaxCustCapital":
                        return (pValue / 10000).ToString(ConstantString.STR_AMT_FORMAT_ONE);
                        break;
                    case "WinLossPercert":
                        return pValue.ToString(ConstantString.STR_AMT_FORMAT_ONE) + "%";
                        break;

                }
            }

            return "0";
        }


        private async void LoadCreditResult() {
            IsBusy2 = true;
            try {


                GetMDAgentCredit_AgentCodeInRp _CreditRp = await _repository.GetMDAgentCredit_AgentCodeInAsync(new GetMDAgentCredit_AgentCodeInRt() {
                    pAgentCodeIn = _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn,
                    pLineGrp = LoginInfo.wLineGrp,
                    bPageNum = _UcPagerVM.PageNum,
                    //bPageSize = _UcPagerVM.PageSize,
                    bPageSize = 10,
                    bSort = _UcPagerVM.SortParam
                });

                if (_CreditRp.msg == "OK") {
                    if (_CreditRp.wRecordCount > 0) {
                        MDAgentCredit_AgentCodeInResult = new ObservableCollection<GetMDAgentCredit_AgentCodeInResult>(_CreditRp.wLst);
                        _UcPagerVM.RecordCount = MDAgentCredit_AgentCodeInResult.FirstOrDefault().wRecordCount ?? 0;

                    } else {
                        if (MDAgentCredit_AgentCodeInResult != null)
                            MDAgentCredit_AgentCodeInResult.Clear();
                    }
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, ex.Message);

            } finally {
                IsBusy2 = false;
            }
        }

        private void Show_Detail(string DetailTitle) {
            switch (DetailTitle) {
                case "CREDITRESULT":
                    IsShowCreditResult = !IsShowCreditResult;
                    break;
                case "MTHDATA":
                    IsShowMthData = !IsShowMthData;
                    break;
            }
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private void OnExportExcel() {


            String strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pShowSubLevel={2}"
                                                , "RMDWINLOSSRPT", _spvm.UcAgentCodeVM.AgentData.wAgentCodeIn, _spvm.wCheckBox1);
            Call_ExcelExport(strExtend, "RMDWINLOSSRPT");
        }


        public override void Run_ExportCommand() {

            if (_spvm.UcAgentCodeVM.AgentData.wAgentCodeIn != null) {
                OnExportExcel();
                base.Run_ExportCommand();


            } else {
                ShowMessage(DialogType.Warning, Lang.txtMDWinLossReportWarningMsg);
            }

        }


    }

    public class MthWinLossList {
        public string wTitle { get; set; }
        public string wSubTitle { get; set; }
        public string wYear { get; set; }
        public Color wTitleTextColor { get; set; }
        public Color wColumnColor { get; set; }
        public List<MthWinLossDtl> MthWinLossDtlList { get; set; }

    }

    public class MthWinLossDtl {
        public string wMonth { get; set; }
        public string wPlaceCnt { get; set; }
        public string wMaxCustCapital { get; set; }
        public string wWinLossPercert { get; set; }
        public string wRolling { get; set; }
        public string wWinLoss { get; set; }
        public string wReturnM { get; set; }
        public string wExpireDue { get; set; }
        public string wValueAlign { get; set; }
        public string wColumnColor { get; set; }
        public string wTxtColorRolling { get; set; }
        public string wTxtColorWinLossPercert { get; set; }
        public string wTxtColorWinLoss { get; set; }
        public string wInfoGridTxtColor { get; set; }
        public string wMthTextColor { get; set; }
        public string wTextWeight { get; set; }

    }

}
