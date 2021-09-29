using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Base.ViewModel.UserControls {
    public class UcDataSummaryByPeriodViewModel : ViewModelBase {
        public override void Cleanup() {
            if (__UcCompanyVM != null) {
                __UcCompanyVM.Cleanup();
            }

            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcDataSummaryByPeriodViewModel>(TypeKey);
        }

        private Service.BaseRepository __repository = new Service.BaseRepository();

        #region properties

        #endregion properties

        #region constructor

        public UcDataSummaryByPeriodViewModel() {
            SearchCommand = new RelayCommand(() => OnSearchData());
        }
        #endregion constructor

        #region getter and setter
        private char __wIsHiddenPlay_Rb = 'N';
        public char wIsHiddenPlay_Rb { get { return __wIsHiddenPlay_Rb; } set { Set(() => wIsHiddenPlay_Rb, ref __wIsHiddenPlay_Rb, value); } }
        public bool IsShowHiddenPlay { get { return Check_RoleFunction("SHOWHIDDENPLAY", "AGENT_SUMMARY"); } set { } }
        private Visibility _VisTotalTitle_Rolling = Visibility.Collapsed;
        public Visibility VisTotalTitle_Rolling {
            get { return _VisTotalTitle_Rolling; }
            set { Set(() => VisTotalTitle_Rolling, ref _VisTotalTitle_Rolling, value); }
        }

        private Visibility _VisTotalTitle_Iou = Visibility.Collapsed;
        public Visibility VisTotalTitle_Iou {
            get { return _VisTotalTitle_Iou; }
            set { Set(() => VisTotalTitle_Iou, ref _VisTotalTitle_Iou, value); }
        }

        private bool _IsShow;
        public bool IsShow {
            get { return _IsShow; }
            set {
                Set(() => IsShow, ref _IsShow, value);
                Init();
            }
        }

        private bool _wRbStanda = false;
        public bool wRbStanda {
            get { return _wRbStanda; }
            set {
                Set(() => wRbStanda, ref _wRbStanda, value);
            }
        }

        private bool _wRbNameShow = true;
        public bool wRbNameShow {
            get { return _wRbNameShow; }
            set {
                Set(() => wRbNameShow, ref _wRbNameShow, value);
            }
        }

        private string _AgentCodeIn = "";
        public string AgentCodeIn {
            get { return _AgentCodeIn; }
            set { Set(() => AgentCodeIn, ref _AgentCodeIn, value); }
        }

        private int _CompNo;
        public int CompNo {
            get { return _CompNo; }
            set { Set(() => CompNo, ref _CompNo, value); }
        }

        private string _wCageCodeIn;
        public string wCageCodeIn { get { return _wCageCodeIn; } set { Set(() => wCageCodeIn, ref _wCageCodeIn, value); } }

        private string _LocationGrp = "";
        public string LocationGrp {
            get { return _LocationGrp; }
            set { Set(() => LocationGrp, ref _LocationGrp, value); }
        }

        private string _Type;
        public string Type {
            get { return _Type; }
            set { Set(() => Type, ref _Type, value); }
        }

        private string _Title;
        public string Title {
            get { return _Title; }
            set { Set(() => Title, ref _Title, value); }
        }

        private string _TotalTitle;
        public string TotalTitle {
            get { return _TotalTitle; }
            set { Set(() => TotalTitle, ref _TotalTitle, value); }
        }

        private string _Total;
        public string Total {
            get { return _Total; }
            set { Set(() => Total, ref _Total, value); }
        }

        private string _NumberTitle;
        public string NumberTitle {
            get { return _NumberTitle; }
            set { Set(() => NumberTitle, ref _NumberTitle, value); }
        }

        private string _Cycle;
        public string Cycle {
            get { return _Cycle; }
            set { Set(() => Cycle, ref _Cycle, value); }
        }

        private UcDateViewModel _UcDateVM;
        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowYear = true;
                    _UcDateVM.wYearText = Lang.global_txtYearMth;

                }
                return _UcDateVM;
            }
        }

        private UcCompanyViewModel __UcCompanyVM;

        public UcCompanyViewModel UcCompanyVM {
            get {
                if (__UcCompanyVM == null) {
                    __UcCompanyVM = new UcCompanyViewModel();
                    __UcCompanyVM.IsShowCurrCode = false;
                    __UcCompanyVM.IsShowLocation = true;
                    __UcCompanyVM.IsShowComp = false;
                    __UcCompanyVM.IsShowCage = false;
                    __UcCompanyVM.wLocationText = Lang.txtArea;
                    __UcCompanyVM.wCompNo = 0;
                    __UcCompanyVM.wLocation = string.Empty;
                }
                return __UcCompanyVM;
            }
        }

        private List<AgentSummaryMonthModel> _ValueLst;
        public List<AgentSummaryMonthModel> ValueLst {
            get { return _ValueLst; }
            set { Set(() => ValueLst, ref _ValueLst, value); }
        }

        #endregion getter and setter

        #region ICommand
        public RelayCommand SearchCommand { get; set; }

        private RelayCommand _ShowHiddenPlay_RbCommand;
        public RelayCommand ShowHiddenPlay_RbCommand {
            get {
                if (_ShowHiddenPlay_RbCommand == null) {
                    _ShowHiddenPlay_RbCommand = new RelayCommand(OnShowHiddenPlay_RbCommand);
                }
                return _ShowHiddenPlay_RbCommand;
            }
        }
        private void OnShowHiddenPlay_RbCommand() {
            if (wIsHiddenPlay_Rb == 'Y') {
                wIsHiddenPlay_Rb = 'N';
                SearchStr = "查數易 - 轉碼概況月份 - 顯示保密玩";
                Check_ActionCodeProcess("SHOWHIDDENPLAY", new ModelBase { bFunctionCd = ViewModelCode.AGENT_SUMMARY, bType = "wIsHiddenPlay_Rb" }, ViewModelCode.AGENT_SUMMARY, null);
                SearchStr = "";
            }else
                LoadRollingData();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "AGENT_SUMMARY" && pActionType == "SHOWHIDDENPLAY") {
                if (pParam.bType == "wIsHiddenPlay_Rb") {
                    wIsHiddenPlay_Rb = 'Y';
                    LoadRollingData();
                }
            }
        }
        #endregion ICommand

        #region function
        public void OnSearchData() {
            LoadData();
        }

        private void Init() {
            if (_Type == "IOU") {
                VisTotalTitle_Iou = Visibility.Visible;
                Title = Lang.txtIOUOfOverDue;
                NumberTitle = Lang.txtOverDue;
                TotalTitle = Lang.txtTotalOverDue;
            } else {
                VisTotalTitle_Rolling = Visibility.Visible;
                Title = Lang.txtAgentRollingMonth;
                NumberTitle = Lang.txtRollingMonth;
                TotalTitle = Lang.txtTotalMonth;
            }
            LoadData();
        }

        private void LoadData() {
            if (!IsShow) {
                return;
            }
            Cycle = UcDateVM.wYear + Lang.txtAnnual;
            if (_Type == "IOU") {
                LoadIouData();
            } else {
                LoadRollingData();
            }
        }

        /// <summary>
        /// 過期次數
        /// </summary>
        private async void LoadIouData() {
            try {
                IsBusy = true;
                GetAgentSummaryCredit_OverdueCntRp _rp = new GetAgentSummaryCredit_OverdueCntRp();
                _rp = await __repository.GetAgentSummaryCredit_OverdueCnt(new GetAgentSummaryCredit_OverdueCntRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pYear = _UcDateVM.wYear
                });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        List<AgentSummaryMonthModel> _amLst = new List<AgentSummaryMonthModel>();
                        int? _count = 0;
                        _rp.wLst.ToList().ForEach(a => {
                            _amLst.Add(new AgentSummaryMonthModel() {
                                type = "IOU",
                                wMonth = a.wMonth,
                                wCnt = a.wOverdueCount.ToString()
                            });
                            _count += a.wOverdueCount;
                        });
                        Total = _count.ToString();
                        ValueLst = _amLst;
                    } else {
                        if (ValueLst != null) {
                            ValueLst = null;
                        }
                        Total = "0";
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception e) {

                throw;
            } finally {
                IsBusy = false;
            }
        }

        /// <summary>
        /// 轉碼月份
        /// </summary>
        private async void LoadRollingData() {
            try {
                IsBusy = true;
                GetAgentSummary_RollingMonthLstRp _rp = new GetAgentSummary_RollingMonthLstRp();
                _rp = await __repository.GetAgentSummary_RollingMonthLst(new GetAgentSummary_RollingMonthLstRt() {
                    pAgentCodeIn = AgentCodeIn,
                    pYear = _UcDateVM.wYear,
                    pCompNo = 0,//CompNo, R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
                    pCageCodeIn = __UcCompanyVM.wCageCodeIn,//wCageCodeIn, R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
                    pLocationGrp = __UcCompanyVM.SelectedLocation.wLocationGrp,//LocationGrp R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
                    pShowSubLevel = wRbNameShow ? "Y" : "N",
                    pWithHiddenPlay = wIsHiddenPlay_Rb //OP#44927,保密玩
                });
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        List<AgentSummaryMonthModel> _amLst = new List<AgentSummaryMonthModel>();
                        int _count = 0;
                        _rp.wLst.ToList().ForEach(a => {
                            _amLst.Add(new AgentSummaryMonthModel() {
                                type = "ROLLING",
                                wMonth = a.wMonth
                            });
                            _count++;
                        });
                        Total = _count.ToString();
                        ValueLst = _amLst;
                    } else {
                        if (ValueLst != null) {
                            ValueLst = null;
                        }
                        Total = "0";
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception e) {

                throw;
            } finally {
                IsBusy = false;
            }
        }


        #endregion function
    }

}
