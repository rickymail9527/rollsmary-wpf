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
    public class UcCRMDataSummaryByPeriodViewModel : ViewModelBase {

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

        public UcCRMDataSummaryByPeriodViewModel() {
            SearchCommand = new RelayCommand(() => OnSearchData());
        }
        #endregion constructor

        #region getter and setter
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
                    _UcDateVM.PropertyChanged += __UcDateVM_PropertyChanged;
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

        #region month item
        private MthItem _MthItem_1;
        public MthItem MthItem_1 {
            get { return _MthItem_1; }
            set { Set(() => MthItem_1, ref _MthItem_1, value); }
        }

        private MthItem _MthItem_2;
        public MthItem MthItem_2 {
            get { return _MthItem_2; }
            set { Set(() => MthItem_2, ref _MthItem_2, value); }
        }

        private MthItem _MthItem_3;
        public MthItem MthItem_3 {
            get { return _MthItem_3; }
            set { Set(() => MthItem_3, ref _MthItem_3, value); }
        }

        private MthItem _MthItem_4;
        public MthItem MthItem_4 {
            get { return _MthItem_4; }
            set { Set(() => MthItem_4, ref _MthItem_4, value); }
        }

        private MthItem _MthItem_5;
        public MthItem MthItem_5 {
            get { return _MthItem_5; }
            set { Set(() => MthItem_5, ref _MthItem_5, value); }
        }

        private MthItem _MthItem_6;
        public MthItem MthItem_6 {
            get { return _MthItem_6; }
            set { Set(() => MthItem_6, ref _MthItem_6, value); }
        }

        private MthItem _MthItem_7;
        public MthItem MthItem_7 {
            get { return _MthItem_7; }
            set { Set(() => MthItem_7, ref _MthItem_7, value); }
        }

        private MthItem _MthItem_8;
        public MthItem MthItem_8 {
            get { return _MthItem_8; }
            set { Set(() => MthItem_8, ref _MthItem_8, value); }
        }
        private MthItem _MthItem_9;
        public MthItem MthItem_9 {
            get { return _MthItem_9; }
            set { Set(() => MthItem_9, ref _MthItem_9, value); }
        }

        private MthItem _MthItem_10;
        public MthItem MthItem_10 {
            get { return _MthItem_10; }
            set { Set(() => MthItem_10, ref _MthItem_10, value); }
        }

        private MthItem _MthItem_11;
        public MthItem MthItem_11 {
            get { return _MthItem_11; }
            set { Set(() => MthItem_11, ref _MthItem_11, value); }
        }

        private MthItem _MthItem_12;
        public MthItem MthItem_12 {
            get { return _MthItem_12; }
            set { Set(() => MthItem_12, ref _MthItem_12, value); }
        }
        #endregion

        #endregion getter and setter

        #region ICommand
        public RelayCommand SearchCommand { get; set; }
        #endregion ICommand

        #region function
        public void OnSearchData() {
            LoadData();
        }

        private void __UcDateVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wYear":
                    LoadRollingData();
                    break;
                case "wMonth":

                    break;

                default:
                    break;
            }
        }

        public void Init() {

            Title = Lang.txtAgentRollingMonth;
            TotalTitle = Lang.txtTotalMonth;

            LoadData();
        }

        private void LoadData() {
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
                    pCompNo = 0,// CompNo,  R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
                    pCageCodeIn = UcCompanyVM.wCageCodeIn,//wCageCodeIn, R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
                    pLocationGrp = UcCompanyVM.SelectedLocation.wLocationGrp//LocationGrp R#42157 (OP#15600) 戶口有轉碼月份FILTER錯誤 20180125
                });
                if (_rp.msg == "OK") {
                    TotalTitle = Lang.txtTotalMonth + Lang.txtAltogether + _rp.wRecordCount.ToString() + Lang.txtMth;
                    if (_rp.wRecordCount > 0) {
                        MthItem_1 = getMthItem("01", _rp.wLst.ToList());
                        MthItem_2 = getMthItem("02", _rp.wLst.ToList());
                        MthItem_3 = getMthItem("03", _rp.wLst.ToList());
                        MthItem_4 = getMthItem("04", _rp.wLst.ToList());
                        MthItem_5 = getMthItem("05", _rp.wLst.ToList());
                        MthItem_6 = getMthItem("06", _rp.wLst.ToList());
                        MthItem_7 = getMthItem("07", _rp.wLst.ToList());
                        MthItem_8 = getMthItem("08", _rp.wLst.ToList());
                        MthItem_9 = getMthItem("09", _rp.wLst.ToList());
                        MthItem_10 = getMthItem("10", _rp.wLst.ToList());
                        MthItem_11 = getMthItem("11", _rp.wLst.ToList());
                        MthItem_12 = getMthItem("12", _rp.wLst.ToList());

                        //List<AgentSummaryMonthModel> _amLst = new List<AgentSummaryMonthModel>();
                        //    int _count = 0;
                        //    _rp.wLst.ToList().ForEach(a => {
                        //        _amLst.Add(new AgentSummaryMonthModel() {
                        //            type = "ROLLING",
                        //            wMonth = a.wMonth
                        //        });
                        //        _count++;
                        //    });
                        //    Total = _count.ToString();
                        //    ValueLst = _amLst;
                        //} else {
                        //    if (ValueLst != null) {
                        //        ValueLst = null;
                        //    }
                        //    Total = "0";
                    } else {
                        MthItem rt = new MthItem { Mth = "", fontColor = "#afbdcc", BackColor = "#959ea5" };
                        MthItem_1 = rt;
                        MthItem_2 = rt;
                        MthItem_3 = rt;
                        MthItem_4 = rt;
                        MthItem_5 = rt;
                        MthItem_6 = rt;
                        MthItem_7 = rt;
                        MthItem_8 = rt;
                        MthItem_9 = rt;
                        MthItem_10 = rt;
                        MthItem_11 = rt;
                        MthItem_12 = rt;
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

        private MthItem getMthItem(string pMth, List<GetAgentSummary_RollingMonthLstResult> pList) {
            bool _isExist = pList.Any(x => x.wMonth.Equals(pMth));
            MthItem rt = new MthItem();
            rt.Mth = pMth;
            rt.BackColor = _isExist ? "#6daded" : "#959ea5";
            rt.fontColor = _isExist ? "#edf1f4" : "#afbdcc";
            return rt;

        }
        #endregion function
    }

    public class MthItem {
        public string Mth { get; set; }
        public string fontColor { get; set; }
        public string BackColor { get; set; }
    }
}
