using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.CreditControl.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.CreditControl.ViewModel.UserControls {
    public class CreditTabItemViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CreditTabItemViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();
        private Amount10kConvertor __converter_10K = new Amount10kConvertor();
        private string _SelectedAgentCodeIn = string.Empty;

        //Data Binding
        private bool __IsMarkerStatusBusy = false;
        public bool IsMarkerStatusBusy {
            get { return __IsMarkerStatusBusy; }
            set { Set(() => IsMarkerStatusBusy, ref __IsMarkerStatusBusy, value); }
        }

        private ObservableCollection<GetCreditControlMarkerSummaryResult> __CreditControlMarkerTypeC_Summary = new ObservableCollection<GetCreditControlMarkerSummaryResult>();
        public ObservableCollection<GetCreditControlMarkerSummaryResult> CreditControlMarkerTypeC_Summary {
            get { return __CreditControlMarkerTypeC_Summary; }
            set { Set(() => CreditControlMarkerTypeC_Summary, ref __CreditControlMarkerTypeC_Summary, value); }
        }

        private ObservableCollection<GetCreditControlMarkerSummaryResult> __CreditControlMarkerTypeM_Summary = new ObservableCollection<GetCreditControlMarkerSummaryResult>();
        public ObservableCollection<GetCreditControlMarkerSummaryResult> CreditControlMarkerTypeM_Summary {
            get { return __CreditControlMarkerTypeM_Summary; }
            set { Set(() => CreditControlMarkerTypeM_Summary, ref __CreditControlMarkerTypeM_Summary, value); }
        }


        private ObservableCollection<GetCreditControlMarkerSummaryResult> __CreditControlMarkerTypeT_Summary = new ObservableCollection<GetCreditControlMarkerSummaryResult>();
        public ObservableCollection<GetCreditControlMarkerSummaryResult> CreditControlMarkerTypeT_Summary {
            get { return __CreditControlMarkerTypeT_Summary; }
            set { Set(() => CreditControlMarkerTypeT_Summary, ref __CreditControlMarkerTypeT_Summary, value); }
        }


        //<!--聯絡記錄-->
        private ObservableCollection<GetCreditControlAgentContactHistoryV2Result> __ContactHistoryData;
        public ObservableCollection<GetCreditControlAgentContactHistoryV2Result> ContactHistoryData {
            get { return __ContactHistoryData; }
            set { Set(() => ContactHistoryData, ref __ContactHistoryData, value); }
        }

        public string __AgentCreateDateStr = string.Format("{0}:", Lang.wAgentCreateDate);
        public string AgentCreateDateStr { get { return __AgentCreateDateStr; } set { Set(() => AgentCreateDateStr, ref __AgentCreateDateStr, value); } }

        public string __MarkerTabTypeC_Header = string.Format("{0}{1}{2}{3}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeC);
        public string MarkerTabTypeC_Header { get { return __MarkerTabTypeC_Header; } set { Set(() => MarkerTabTypeC_Header, ref __MarkerTabTypeC_Header, string.Format("{0}{1}{2}{3}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeC)); } }

        private string __wReturMarkerSUM_C = "";
        public string wReturMarkerSUM_C { get { return __wReturMarkerSUM_C; } set { Set(() => wReturMarkerSUM_C, ref __wReturMarkerSUM_C, value); } }

        private string __wReturnPenaltySUM_C = "";
        public string wReturnPenaltySUM_C { get { return __wReturnPenaltySUM_C; } set { Set(() => wReturnPenaltySUM_C, ref __wReturnPenaltySUM_C, value); } }

        public string __MarkerTabTypeM_Header = string.Format("{0}{1}{2}{3}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeM);
        public string MarkerTabTypeM_Header { get { return __MarkerTabTypeM_Header; } set { Set(() => MarkerTabTypeM_Header, ref __MarkerTabTypeM_Header, string.Format("{0}{1}{2}{3}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeM)); } }
        
        private string __wReturMarkerSUM_M = "";
        public string wReturMarkerSUM_M { get { return __wReturMarkerSUM_M; } set { Set(() => wReturMarkerSUM_M, ref __wReturMarkerSUM_M, value); } }

        private string __wReturnPenaltySUM_M = "";
        public string wReturnPenaltySUM_M { get { return __wReturnPenaltySUM_M; } set { Set(() => wReturnPenaltySUM_M, ref __wReturnPenaltySUM_M, value); } }

        public string __MarkerTabTypeT_Header = string.Format("{0}{1}{2}{3}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeT);
        public string MarkerTabTypeT_Header { get { return __MarkerTabTypeT_Header; } set { Set(() => MarkerTabTypeT_Header, ref __MarkerTabTypeT_Header, string.Format("{0}{1}{2}{3}", LoginInfo.wYearMth.Substring(0, 4), Lang.txtCutoff, LoginInfo.wYearMth.Substring(4, 2), Lang.wMontly + Lang.txtMarkerReturnTypeT)); } }

        private string __wReturMarkerSUM_T = "";
        public string wReturMarkerSUM_T { get { return __wReturMarkerSUM_T; } set { Set(() => wReturMarkerSUM_T, ref __wReturMarkerSUM_T, value); } }

        private string __wReturnPenaltySUM_T = "";
        public string wReturnPenaltySUM_T { get { return __wReturnPenaltySUM_T; } set { Set(() => wReturnPenaltySUM_T, ref __wReturnPenaltySUM_T, value); } }



        private GetCreditControlAgentResult __CreditControlAgent;
        public GetCreditControlAgentResult CreditControlAgent {
            get { return __CreditControlAgent; }
            set { Set(() => CreditControlAgent, ref __CreditControlAgent, value); }
        }

        //<!--方案及約見紀錄-->
        private ObservableCollection<GetCreditControlAgentContactHistoryV2Result> __ContactMethordAndMeetingHistoryData;
        public ObservableCollection<GetCreditControlAgentContactHistoryV2Result> ContactMethordAndMeetingHistoryData {
            get { return __ContactMethordAndMeetingHistoryData; }
            set { Set(() => ContactMethordAndMeetingHistoryData, ref __ContactMethordAndMeetingHistoryData, value); }
        }

        //<!--通報機制-->
        private ObservableCollection<GetCreditControlNotice_ByAgentCodeInResult> __NoticeHistoryData;
        public ObservableCollection<GetCreditControlNotice_ByAgentCodeInResult> NoticeHistoryData {
            get { return __NoticeHistoryData; }
            set { Set(() => NoticeHistoryData, ref __NoticeHistoryData, value); }
        }

        //<!--利息問題-->
        private ObservableCollection<GetCreditControlPenaltyProblem_ByAgentCodeInResult> __PenaltyProblemHistoryData;
        public ObservableCollection<GetCreditControlPenaltyProblem_ByAgentCodeInResult> PenaltyProblemHistoryData {
            get { return __PenaltyProblemHistoryData; }
            set { Set(() => PenaltyProblemHistoryData, ref __PenaltyProblemHistoryData, value); }
        }

        //<!--評估及意見-->
        private ObservableCollection<GetCreditControlAssessV2Result> __AssessHistoryData;
        public ObservableCollection<GetCreditControlAssessV2Result> AssessHistoryData {
            get { return __AssessHistoryData; }
            set { Set(() => AssessHistoryData, ref __AssessHistoryData, value); }
        }

        private ICommand _PopPageCommand;
        public ICommand PopPageCommand {
            get {
                if (_PopPageCommand == null) {
                    _PopPageCommand = new RelayCommand<object>((param) => Pop_Page(param as object));
                }
                return _PopPageCommand;
            }
        }

        private ICommand _editAssessGrid;
        public ICommand editAssessGrid {
            get {
                if (_editAssessGrid == null) {
                    _editAssessGrid = new RelayCommand<object>((param) => EditAssessData(param));
                }
                return _editAssessGrid;
            }
        }

        private ICommand _editContactGrid;
        public ICommand editContactGrid {
            get {
                if (_editContactGrid == null) {
                    _editContactGrid = new RelayCommand<object>((param) => EditContactData(param));
                }
                return _editContactGrid;
            }
        }

        private ICommand _editPenaltyProblemGrid;
        public ICommand editPenaltyProblemGrid {
            get {
                if (_editPenaltyProblemGrid == null) {
                    _editPenaltyProblemGrid = new RelayCommand<object>((param) => EditPenaltyProblemData(param));
                }
                return _editPenaltyProblemGrid;
            }
        }

        private string __ItemLabel = string.Empty;
        public string ItemLabel { get { return __ItemLabel; } set { Set(() => ItemLabel, ref __ItemLabel, value); } }

        private DateTime? __SolutionExpDate = null;
        public DateTime? SolutionExpDate { get { return __SolutionExpDate; } set { Set(() => SolutionExpDate, ref __SolutionExpDate, value); } }

        private Visibility __MarkerReturnVis = Visibility.Visible;
        public Visibility MarkerReturnVis { get { return __MarkerReturnVis; } set { Set(() => MarkerReturnVis, ref __MarkerReturnVis, value); } }

        private Visibility __MarkerReturnCVis = Visibility.Visible;
        public Visibility MarkerReturnCVis { get { return __MarkerReturnCVis; } set { Set(() => MarkerReturnCVis, ref __MarkerReturnCVis, value); } }

        private Visibility __MarkerReturnMVis = Visibility.Visible;
        public Visibility MarkerReturnMVis { get { return __MarkerReturnMVis; } set { Set(() => MarkerReturnMVis, ref __MarkerReturnMVis, value); } }

        private Visibility __MarkerReturnTVis = Visibility.Visible;
        public Visibility MarkerReturnTVis { get { return __MarkerReturnTVis; } set { Set(() => MarkerReturnTVis, ref __MarkerReturnTVis, value); } }

        private Visibility __MarkerReturnInfoVis = Visibility.Visible;
        public Visibility MarkerReturnInfoVis { get { return __MarkerReturnInfoVis; } set { Set(() => MarkerReturnInfoVis, ref __MarkerReturnInfoVis, value); } }

        private bool __MarkerReturnIsSelected = true;
        public bool MarkerReturnIsSelected { get { return __MarkerReturnIsSelected; } set { Set(() => MarkerReturnIsSelected, ref __MarkerReturnIsSelected, value); } }

        private bool __MarkerReturnMIsSelected = true;
        public bool MarkerReturnMIsSelected { get { return __MarkerReturnMIsSelected; } set { Set(() => MarkerReturnMIsSelected, ref __MarkerReturnMIsSelected, value); } }

        private bool __MarkerReturnCIsSelected = true;
        public bool MarkerReturnCIsSelected { get { return __MarkerReturnCIsSelected; } set { Set(() => MarkerReturnCIsSelected, ref __MarkerReturnCIsSelected, value); } }

        private bool __MarkerReturnTIsSelected = true;
        public bool MarkerReturnTIsSelected { get { return __MarkerReturnTIsSelected; } set { Set(() => MarkerReturnTIsSelected, ref __MarkerReturnTIsSelected, value); } }

        private Visibility __OtherVis = Visibility.Visible;
        public Visibility OtherVis { get { return __OtherVis; } set { Set(() => OtherVis, ref __OtherVis, value); } }

        private bool __OtherIsSelected = false;
        public bool OtherIsSelected { get { return __OtherIsSelected; } set { Set(() => OtherIsSelected, ref __OtherIsSelected, value); } }

        #region 聯絡資料
        public void Load_AgentContactDetail(string pAgentCodeIn, CreditTabItemVisType pTabItem) {
            _SelectedAgentCodeIn = pAgentCodeIn;

            switch (pTabItem) {
                case CreditTabItemVisType.All:
                    MarkerReturnVis = Visibility.Visible;
                    MarkerReturnCVis = Visibility.Visible;
                    MarkerReturnMVis = Visibility.Visible;
                    MarkerReturnTVis = Visibility.Visible;
                    MarkerReturnInfoVis = Visibility.Visible;
                    OtherVis = Visibility.Visible;

                    MarkerReturnIsSelected = true;
                    MarkerReturnCIsSelected = false;
                    MarkerReturnMIsSelected = false;
                    MarkerReturnTIsSelected = false;
                    OtherIsSelected = false;
                    break;

                case CreditTabItemVisType.Marker:
                    MarkerReturnVis = Visibility.Visible;
                    MarkerReturnCVis = Visibility.Visible;
                    MarkerReturnMVis = Visibility.Visible;
                    MarkerReturnTVis = Visibility.Visible;
                    MarkerReturnInfoVis = Visibility.Visible;
                    OtherVis = Visibility.Collapsed;

                    MarkerReturnIsSelected = true;
                    MarkerReturnCIsSelected = false;
                    MarkerReturnMIsSelected = false;
                    MarkerReturnTIsSelected = false;
                    OtherIsSelected = false;
                    break;

                case CreditTabItemVisType.MarkerC:
                    MarkerReturnVis = Visibility.Collapsed;
                    MarkerReturnCVis = Visibility.Visible;
                    MarkerReturnMVis = Visibility.Collapsed;
                    MarkerReturnTVis = Visibility.Collapsed;
                    MarkerReturnInfoVis = Visibility.Collapsed;
                    OtherVis = Visibility.Collapsed;

                    MarkerReturnIsSelected = false;
                    MarkerReturnCIsSelected = true;
                    MarkerReturnMIsSelected = false;
                    MarkerReturnTIsSelected = false;
                    OtherIsSelected = false;
                    break;

                case CreditTabItemVisType.MarkerM:
                    MarkerReturnVis = Visibility.Collapsed;
                    MarkerReturnCVis = Visibility.Collapsed;
                    MarkerReturnMVis = Visibility.Visible;
                    MarkerReturnTVis = Visibility.Collapsed;
                    MarkerReturnInfoVis = Visibility.Collapsed;
                    OtherVis = Visibility.Collapsed;

                    MarkerReturnIsSelected = false;
                    MarkerReturnCIsSelected = false;
                    MarkerReturnMIsSelected = true;
                    MarkerReturnTIsSelected = false;
                    OtherIsSelected = false;
                    break;
                case CreditTabItemVisType.MarkerT:
                    MarkerReturnVis = Visibility.Collapsed;
                    MarkerReturnCVis = Visibility.Collapsed;
                    MarkerReturnMVis = Visibility.Collapsed;
                    MarkerReturnTVis = Visibility.Visible;
                    MarkerReturnInfoVis = Visibility.Collapsed;
                    OtherVis = Visibility.Collapsed;

                    MarkerReturnIsSelected = false;
                    MarkerReturnCIsSelected = false;
                    MarkerReturnMIsSelected =false;
                    MarkerReturnTIsSelected = true;
                    OtherIsSelected = false;
                    break;

                case CreditTabItemVisType.Other:
                    MarkerReturnVis = Visibility.Collapsed;
                    MarkerReturnCVis = Visibility.Collapsed;
                    MarkerReturnMVis = Visibility.Collapsed;
                    MarkerReturnTVis = Visibility.Collapsed;
                    MarkerReturnInfoVis = Visibility.Visible;
                    OtherVis = Visibility.Visible;

                    MarkerReturnIsSelected = false;
                    MarkerReturnCIsSelected = false;
                    MarkerReturnMIsSelected = false;
                    MarkerReturnTIsSelected = false;
                    OtherIsSelected = true;
                    break;
            }

            Load_AgentData(pAgentCodeIn);

            //if (pTabItem == CreditTabItemVisType.All || pTabItem == CreditTabItemVisType.Marker) {
            //    Load_MarkerTypeC_Summary(pAgentCodeIn); // 現碼還M
            //    Load_MarkerTypeM_Summary(pAgentCodeIn); // M還M
            //}

            if (pTabItem == CreditTabItemVisType.All || pTabItem == CreditTabItemVisType.MarkerC) {
                Load_MarkerTypeC_Summary(pAgentCodeIn); // 現碼還M
            }

            if (pTabItem == CreditTabItemVisType.All || pTabItem == CreditTabItemVisType.MarkerM) {
                Load_MarkerTypeM_Summary(pAgentCodeIn); // M還M
            }

            if (pTabItem == CreditTabItemVisType.All || pTabItem == CreditTabItemVisType.MarkerT) {
                Load_MarkerTypeT_Summary(pAgentCodeIn); // M還M
            }

            if (pTabItem == CreditTabItemVisType.All || pTabItem == CreditTabItemVisType.Other) {
                Load_ContactHistory(pAgentCodeIn); // 聯絡記錄 & 方案及約見紀錄
                Load_NoticeHistory(pAgentCodeIn); // 通報紀錄
                Load_PenaltyProblemHistory(pAgentCodeIn); // 利息問題
                Load_Assess(pAgentCodeIn); // 評估及意見
            }
        }

        public async void Load_MarkerTypeC_Summary(string pAgentCodeIn) {
            try {
                IsMarkerStatusBusy = true;
                GetCreditControlMarkerSummaryRp _u = await _repository.GetCreditControlMarkerSummaryAsync(new GetCreditControlMarkerSummaryRt() { pAgentCodeIn = pAgentCodeIn, pReturnType = "C" });

                if (_u.wRecordCount > 0) {
                    CreditControlMarkerTypeC_Summary = new ObservableCollection<GetCreditControlMarkerSummaryResult>(_u.wLst);
                    //MarkerTabTypeC_Header = Convert.ToDecimal(Func.GetValueByBase(CreditControlMarkerTypeC_Summary.FirstOrDefault().wTtlOutStanding)).ToString("###億####.#萬;-###億####.#萬");
                    wReturMarkerSUM_C = Func.GetValueByBase(CreditControlMarkerTypeC_Summary.Sum(s => s.wOverDueAmountHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                    wReturnPenaltySUM_C = Func.GetValueByBase(CreditControlMarkerTypeC_Summary.Sum(s => s.wPenaltyHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;

                } else {
                    CreditControlMarkerTypeC_Summary = null;
                    wReturMarkerSUM_C = "0" + Lang.global_txtTenk;
                    wReturnPenaltySUM_C = "0" + Lang.global_txtTenk;
                }
                RaisePropertyChanged("wReturMarkerSUM");
            } finally {
                IsMarkerStatusBusy = false;
            }
        }

        public async void Load_MarkerTypeM_Summary(string pAgentCodeIn) {
            try {
                IsMarkerStatusBusy = true;
                GetCreditControlMarkerSummaryRp _u = await _repository.GetCreditControlMarkerSummaryAsync(new GetCreditControlMarkerSummaryRt() { pAgentCodeIn = pAgentCodeIn, pReturnType = "M" });

                if (_u.wRecordCount > 0) {
                    CreditControlMarkerTypeM_Summary = new ObservableCollection<GetCreditControlMarkerSummaryResult>(_u.wLst);
                    //MarkerTabTypeM_Header = Convert.ToDecimal(Func.GetValueByBase(CreditControlMarkerTypeM_Summary.FirstOrDefault().wTtlOutStanding)).ToString("###億####.#萬;-###億####.#萬");
                    wReturMarkerSUM_M = Func.GetValueByBase(CreditControlMarkerTypeM_Summary.Sum(s => s.wAmountHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                    wReturnPenaltySUM_M = Func.GetValueByBase(CreditControlMarkerTypeM_Summary.Sum(s => s.wPenaltyHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                } else {
                    CreditControlMarkerTypeM_Summary = null;
                }
            } finally {
                IsMarkerStatusBusy = false;
            }
        }

        public async void Load_MarkerTypeT_Summary(string pAgentCodeIn) {
            try {
                IsMarkerStatusBusy = true;
                GetCreditControlMarkerSummaryRp _u = await _repository.GetCreditControlMarkerSummaryAsync(new GetCreditControlMarkerSummaryRt() { pAgentCodeIn = pAgentCodeIn, pReturnType = "T" });

                if (_u.wRecordCount > 0) {
                    CreditControlMarkerTypeT_Summary = new ObservableCollection<GetCreditControlMarkerSummaryResult>(_u.wLst);
                    wReturMarkerSUM_T = Func.GetValueByBase(CreditControlMarkerTypeT_Summary.Sum(s => s.wAmountHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                    wReturnPenaltySUM_T = Func.GetValueByBase(CreditControlMarkerTypeT_Summary.Sum(s => s.wPenaltyHKD) ?? 0).ToString(ConstantString.STR_AMT_FORMAT) + Lang.global_txtTenk;
                } else {
                    CreditControlMarkerTypeT_Summary = null;
                }
            } finally {
                IsMarkerStatusBusy = false;
            }
        }


        // 聯絡記錄 & 方案及約見紀錄
        public async void Load_ContactHistory(string pAgentCodeIn) {
            GetCreditControlAgentContactHistoryV2Rp _u = await _repository.GetCreditControlAgentContactHistoryV2Async(new GetCreditControlAgentContactHistoryV2Rt() { pAgentCodeIn = pAgentCodeIn, pIsAll = 'N' });

            if (_u.wRecordCount > 0) {
                ContactHistoryData = new ObservableCollection<GetCreditControlAgentContactHistoryV2Result>(_u.wLst);
                ContactMethordAndMeetingHistoryData = new ObservableCollection<GetCreditControlAgentContactHistoryV2Result>(_u.wLst.Where(q => q.wResponse != ""));
                if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                    if (ContactHistoryData.OrderByDescending(q => q.wCurDateTime).FirstOrDefault().wLabel != null) {
                        ItemLabel = ContactHistoryData.OrderByDescending(q => q.wCurDateTime).FirstOrDefault().wLabel;
                    }
                }
                RaisePropertyChanged("ItemLabel");

                if (ContactHistoryData.FirstOrDefault().wSolutionExpDate != null) {
                    //記錄原本方案到期日
                    SolutionExpDate = ((DateTime)ContactHistoryData.FirstOrDefault().wSolutionExpDate).AddDays(0 - ContactHistoryData.FirstOrDefault().wSolutionExtDay);
                } else {
                    SolutionExpDate = null;
                }
                RaisePropertyChanged("SolutionExpDate");
            } else {
                ContactHistoryData = null;
                ContactMethordAndMeetingHistoryData = null;
            }
        }

        // 通報紀錄
        public async void Load_NoticeHistory(string pAgentCodeIn) {
            GetCreditControlNotice_ByAgentCodeInRp _u = await _repository.GetCreditControlNotice_ByAgentCodeInAsync(new GetCreditControlNotice_ByAgentCodeInRt() { pAgentCodeIn = pAgentCodeIn, pIsAll = 'N' });

            if (_u.wRecordCount > 0) {
                NoticeHistoryData = new ObservableCollection<GetCreditControlNotice_ByAgentCodeInResult>(_u.wLst);
            } else {
                NoticeHistoryData = null;
            }
        }

        // 利息問題
        public async void Load_PenaltyProblemHistory(string pAgentCodeIn) {
            GetCreditControlPenaltyProblem_ByAgentCodeInRp _u = await _repository.GetCreditControlPenaltyProblem_ByAgentCodeInAsync(new GetCreditControlPenaltyProblem_ByAgentCodeInRt() { pAgentCodeIn = pAgentCodeIn, pIsAll = 'N' });
            if (_u.wRecordCount > 0) {
                PenaltyProblemHistoryData = new ObservableCollection<GetCreditControlPenaltyProblem_ByAgentCodeInResult>(_u.wLst);
            } else {
                PenaltyProblemHistoryData = null;
            }
        }

        // 評估及意見
        public async void Load_Assess(string pAgentCodeIn) {
            GetCreditControlAssessV2Rp _u = await _repository.GetCreditControlAssessV2Async(new GetCreditControlAssessV2Rt() { pAgentCodeIn = pAgentCodeIn, pDept = "", pIsAll = 'N' });

            if (_u.wRecordCount > 0) {
                AssessHistoryData = new ObservableCollection<GetCreditControlAssessV2Result>(_u.wLst);
            } else {
                AssessHistoryData = null;
            }
        }

        public async void Load_AgentData(string pAgentCodeIn) {
            CreditControlAgent = null;
            try {
                GetCreditControlAgentRp _u = await _repository.GetCreditControlAgentAsync(new GetCreditControlAgentRt() {
                    pAgentCodeIn = pAgentCodeIn,
                });

                if (_u.wRecordCount > 0) {
                    CreditControlAgent = _u.wLst.FirstOrDefault();
                    AgentCreateDateStr = Lang.wAgentCreateDate + ": " + String.Format("{0:yyyy/MM/dd}", CreditControlAgent.wCreateDate);
                } else {
                    CreditControlAgent = null;
                }
            } finally {
            }
        }
        #endregion

        private void EditAssessData(object pRecord) {
            CreatePopup(typeof(CreditControlAssessView).Module.Name,
                typeof(CreditControlAssessView).FullName,
                "CREDIT_CONTROL_ASSESS_VIEW",
                new ModelBase() { bRowID = ((GetCreditControlAssessV2Result)pRecord).RowID, bAgentCodeIn = _SelectedAgentCodeIn },
                true,
                ActionType.EDIT);

        }

        private void EditContactData(object pRecord) {
            CreatePopup(typeof(CreditControlContactV2View).Module.Name,
                typeof(CreditControlContactV2View).FullName,
                "CREDIT_CONTROL_CONTACT_VIEW",
                new ModelBase() { bRowID = ((GetCreditControlAgentContactHistoryV2Result)pRecord).RowID, bAgentCodeIn = _SelectedAgentCodeIn },
                true,
                ActionType.EDIT);
        }

        private void EditPenaltyProblemData(object pRecord) {

            CreatePopup(typeof(CreditControlPenaltyProblemView).Module.Name,
                typeof(CreditControlPenaltyProblemView).FullName,
                "CREDIT_CONTROL_PENALTYPROBLEM_VIEW",
                new ModelBase() { bRowID = ((GetCreditControlPenaltyProblem_ByAgentCodeInResult)pRecord).RowID, bAgentCodeIn = _SelectedAgentCodeIn },
                true,
                ActionType.EDIT);
        }


        private void Pop_Page(object pValue) {
            string _pPage = (pValue as object[])[0].ToString();
            string _pValue = "";
            object _pRecord = null;

            switch (_pPage) {

                case "IOUC_Detial":
                case "IOUM_Detial":
                case "IOUT_Detial":
                case "Pop_ReturnMarker_C":
                case "Pop_ReturnMarker_M":
                case "Pop_ReturnMarker_T":
                case "Pop_ReturnPenalty_C":
                case "Pop_ReturnPenalty_M":
                case "Pop_ReturnPenalty_T":
                case "Pop_ReturnAll_C":
                case "Pop_ReturnAll_M":
                case "Pop_ReturnAll_T":
                case "ContactHistory":
                case "ContactMthordAndMeetingHistory":
                case "NoticeHistory":
                case "PenaltyProblemeHistory":
                case "AssessHistory":
                    _pRecord = (pValue as object[]).Count() > 1 ? (pValue as object[])[1] : null;
                    break;

                default:
                    _pValue = (pValue as object[]).Count() > 1 ? (pValue as object[])[1].ToString() : "";
                    _pRecord = (pValue as object[]).Count() > 2 ? (pValue as object[])[2] : null;
                    break;
            }

            #region Define GridViewColumn
            var _GridView = new GridView();

            GridViewColumn _Col_wType = new GridViewColumn { Header = Lang.wType, DisplayMemberBinding = new Binding("wType") };
            GridViewColumn _Col_wTranType_IOU = new GridViewColumn { Header = Lang.global_txtTypeCode, DisplayMemberBinding = new Binding("wTranType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUTranTypeLst.Options_IOU } };
            GridViewColumn _Col_wDate = new GridViewColumn { Header = Lang.global_txtInputDate, DisplayMemberBinding = new Binding("wDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wRefNo = new GridViewColumn { Header = Lang.wRefNo, CellTemplate = Application.Current.FindResource("Template_IOURefNo") as DataTemplate };
            GridViewColumn _Col_wCurrCode = new GridViewColumn { Header = Lang.global_txtCurrCode, DisplayMemberBinding = new Binding("wCurrCode") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CurrCodeLst.Options } };
            GridViewColumn _Col_wIOUAmount = new GridViewColumn { Header = Lang.txtCapital, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wReturAmount = new GridViewColumn { Header = Lang.wReturMarker, DisplayMemberBinding = new Binding("wReturnAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wReturnPenalty = new GridViewColumn { Header = Lang.txtReturnPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wOutstanding = new GridViewColumn { Header = Lang.txtOutStandingPrint, DisplayMemberBinding = new Binding("wOutStanding") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wReturnType = new GridViewColumn { Header = Lang.txtRepaymentType, DisplayMemberBinding = new Binding("wReturnType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.IOUReturnTypeOptLst.OptionsAll } };
            GridViewColumn _Col_wReturMarker = new GridViewColumn { Header = Lang.wReturMarker, DisplayMemberBinding = new Binding("wAmount") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };

            GridViewColumn _Col_wPaidAmt = new GridViewColumn { Header = Lang.wPaidAmt, DisplayMemberBinding = new Binding("wTtlReturn") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wContactDate = new GridViewColumn { Header = Lang.wContactDate, DisplayMemberBinding = new Binding("wContactDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wContactMethod = new GridViewColumn { Header = Lang.wContactMethod, DisplayMemberBinding = new Binding("wType") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CreidtControlContactsV2TypeLst.Options } };
            GridViewColumn _Col_wIOUOutstadningTTL = new GridViewColumn { Header = Lang.wTotalCreditDebit, DisplayMemberBinding = new Binding("wIOUOutstadningTTL") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingF = new GridViewColumn { Header = Lang.global_txtForeign, DisplayMemberBinding = new Binding("wIOUOutstandingF") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wIOUOutstandingY = new GridViewColumn { Header = Lang.global_txtOperate, DisplayMemberBinding = new Binding("wIOUOutstandingY") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wPenalty = new GridViewColumn { Header = Lang.wTotalPenalty, DisplayMemberBinding = new Binding("wPenalty") { StringFormat = ConstantString.STR_AMT_FORMAT, Converter = __converter_10K } };
            GridViewColumn _Col_wResponse = new GridViewColumn { Header = Lang.wResponse, CellTemplate = Application.Current.FindResource("Template_Response") as DataTemplate };
            GridViewColumn _Col_wSolution = new GridViewColumn { Header = Lang.wSolution, CellTemplate = Application.Current.FindResource("Template_Solution") as DataTemplate };
            GridViewColumn _Col_wSolutionExpDate = new GridViewColumn { Header = Lang.wSolutionExpDate, DisplayMemberBinding = new Binding("wSolutionExpDate") { StringFormat = ConstantString.STR_DATE } };
            GridViewColumn _Col_wAppointmentStatus = new GridViewColumn { Header = Lang.wAppointmentStatus, DisplayMemberBinding = new Binding("wAppointmentStatus") { Converter = new OptionConverter(), ConverterParameter = Share.Global.OptionLst.CreditControlAppointmentStatusLst.Options } };
            GridViewColumn _Col_wRemark = new GridViewColumn { Header = Lang.wRemark, CellTemplate = Application.Current.FindResource("Template_Remark") as DataTemplate };
            GridViewColumn _Col_wLabel_Display = new GridViewColumn { Header = Lang.wLabel, DisplayMemberBinding = new Binding("wLabel_Display") };
            GridViewColumn _Col_wUpdByCName = new GridViewColumn { Header = Lang.wUpdBy, DisplayMemberBinding = new Binding("wUpdByCName") };
            GridViewColumn _Col_wNotice = new GridViewColumn { Header = Lang.txtNoticeList, DisplayMemberBinding = new Binding("wNotice") };
            GridViewColumn _Col_wPenaltyProblem = new GridViewColumn { Header = Lang.txtPenaltyProblem, DisplayMemberBinding = new Binding("wPenaltyProblem") };
            GridViewColumn _Col_wPenaltyRemark = new GridViewColumn { Header = Lang.txtWavePenalty, DisplayMemberBinding = new Binding("wRemark") };



            #endregion

            string _pReturnType = "C";

            switch (_pPage) {
                case "IOUM_Detial":
                case "Pop_ReturnMarker_M":
                case "Pop_ReturnPenalty_M":
                case "Pop_ReturnAll_M":
                    _pReturnType = "M";
                    break;
                case "IOUT_Detial":
                case "Pop_ReturnMarker_T":
                case "Pop_ReturnPenalty_T":
                case "Pop_ReturnAll_T":
                    _pReturnType = "T";
                    break;
                case "IOUC_Detial":
                case "Pop_ReturnMarker_C":
                case "Pop_ReturnPenalty_C":
                case "Pop_ReturnAll_C":
                default:
                    _pReturnType = "C";
                    break;
            }

            switch (_pPage) {
                case "IOUC_Detial":
                case "IOUM_Detial":
                case "IOUT_Detial":
                    #region "IOUM_Detial"
                    _GridView.Columns.Add(_Col_wType);
                    _GridView.Columns.Add(_Col_wTranType_IOU);
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wIOUAmount);
                    _GridView.Columns.Add(_Col_wReturAmount);
                    _GridView.Columns.Add(_Col_wReturnPenalty);
                    _GridView.Columns.Add(_Col_wOutstanding);
                    _GridView.Columns.Add(_Col_wReturnType);


                    GetCreditControlMarkerDtlRp __PopupMarkerDtl_M_Rp =
                        _repository.GetCreditControlMarkerDtl(new GetCreditControlMarkerDtlRt() {
                            pAgentCodeIn = _SelectedAgentCodeIn,
                            pReturnType = _pReturnType,
                            bPageNum = 1,
                            bPageSize = 20
                        });

                    if (__PopupMarkerDtl_M_Rp.msg == "OK") {
                        if (__PopupMarkerDtl_M_Rp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(__PopupMarkerDtl_M_Rp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopupMarkerDtl_M_Rp.msg);
                    }
                    #endregion "IOUM_Detial"
                    break;


                case "Pop_ReturnMarker_C":
                case "Pop_ReturnMarker_M":
                case "Pop_ReturnMarker_T":
                    #region "Pop_ReturnMarker"
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wReturMarker);
                    _GridView.Columns.Add(_Col_wReturnType);


                    GetCreditControlMarkerSummaryDtlRp __PopupMarkerSummaryDtlMarkerRp =
                        _repository.GetCreditControlMarkerSummaryDtl(new GetCreditControlMarkerSummaryDtlRt() {
                            pAgentCodeIn = _SelectedAgentCodeIn,
                            pReturnType = _pReturnType,
                            pCurrCode = ((GetCreditControlMarkerSummaryResult)_pRecord).wCurrCode,
                            pDate = ((GetCreditControlMarkerSummaryResult)_pRecord).wDate
                        });

                    if (__PopupMarkerSummaryDtlMarkerRp.msg == "OK") {
                        if (__PopupMarkerSummaryDtlMarkerRp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(__PopupMarkerSummaryDtlMarkerRp.wLst.Where(q => q.wAmount != 0)),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopupMarkerSummaryDtlMarkerRp.msg);
                    }
                    #endregion "Pop_ReturnMarker"
                    break;


                case "Pop_ReturnPenalty_C":
                case "Pop_ReturnPenalty_M":
                case "Pop_ReturnPenalty_T":
                    #region "Pop_ReturnPenalty"
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wReturnPenalty);
                    _GridView.Columns.Add(_Col_wReturnType);

                    GetCreditControlMarkerSummaryDtlRp __PopupMarkerSummaryDtlPenaltyRp =
                        _repository.GetCreditControlMarkerSummaryDtl(new GetCreditControlMarkerSummaryDtlRt() {
                            pAgentCodeIn = _SelectedAgentCodeIn,
                            pReturnType = _pReturnType,
                            pCurrCode = ((GetCreditControlMarkerSummaryResult)_pRecord).wCurrCode,
                            pDate = ((GetCreditControlMarkerSummaryResult)_pRecord).wDate
                        });

                    if (__PopupMarkerSummaryDtlPenaltyRp.msg == "OK") {
                        if (__PopupMarkerSummaryDtlPenaltyRp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(__PopupMarkerSummaryDtlPenaltyRp.wLst.Where(q => q.wPenalty != 0)),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopupMarkerSummaryDtlPenaltyRp.msg);
                    }
                    #endregion "Pop_ReturnPenalty"
                    break;


                case "Pop_ReturnAll_C":
                case "Pop_ReturnAll_M":
                case "Pop_ReturnAll_T":
                    #region "Pop_ReturnAll"
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wRefNo);
                    _GridView.Columns.Add(_Col_wCurrCode);
                    _GridView.Columns.Add(_Col_wPaidAmt);
                    _GridView.Columns.Add(_Col_wReturnType);

                    GetCreditControlMarkerSummaryDtlRp __PopupMarkerSummaryDtlAllRp =
                        _repository.GetCreditControlMarkerSummaryDtl(new GetCreditControlMarkerSummaryDtlRt() {
                            pAgentCodeIn = _SelectedAgentCodeIn,
                            pReturnType = _pReturnType,
                            pCurrCode = ((GetCreditControlMarkerSummaryResult)_pRecord).wCurrCode,
                            pDate = ((GetCreditControlMarkerSummaryResult)_pRecord).wDate
                        });

                    if (__PopupMarkerSummaryDtlAllRp.msg == "OK") {
                        if (__PopupMarkerSummaryDtlAllRp.wRecordCount > 0) {
                            CreatePopup_List(new PopupListModel() {
                                pView = _GridView,
                                pDataSet = new List<object>(__PopupMarkerSummaryDtlAllRp.wLst),
                                pTitle = Lang.txtDetailInfo
                            });
                        } else {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + __PopupMarkerSummaryDtlAllRp.msg);
                    }
                    #endregion "Pop_ReturnAll"
                    break;


                case "ContactHistory":
                    #region "ContactHistory"
                    _GridView.Columns.Add(_Col_wContactDate);
                    _GridView.Columns.Add(_Col_wContactMethod);
                    _GridView.Columns.Add(_Col_wIOUOutstadningTTL);
                    _GridView.Columns.Add(_Col_wIOUOutstandingF);
                    _GridView.Columns.Add(_Col_wIOUOutstandingY);
                    _GridView.Columns.Add(_Col_wPenalty);
                    _GridView.Columns.Add(_Col_wResponse);
                    _GridView.Columns.Add(_Col_wSolution);
                    _GridView.Columns.Add(_Col_wSolutionExpDate);
                    _GridView.Columns.Add(_Col_wAppointmentStatus);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wLabel_Display);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    GetCreditControlAgentContactHistoryV2Rp __PopupAgentContentHistoryRp =
                      _repository.GetCreditControlAgentContactHistoryV2(new GetCreditControlAgentContactHistoryV2Rt() {
                          pAgentCodeIn = _SelectedAgentCodeIn,
                          pIncludeSubsidiary = 'N'
                         , pIsAll = 'Y'

                      });
                    if (__PopupAgentContentHistoryRp.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupAgentContentHistoryRp.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    #endregion "ContactHistory"
                    break;

                case "ContactMthordAndMeetingHistory":
                    #region "ContactMthordAndMeetingHistory"
                    _GridView.Columns.Add(_Col_wContactDate);
                    _GridView.Columns.Add(_Col_wContactMethod);
                    _GridView.Columns.Add(_Col_wIOUOutstadningTTL);
                    _GridView.Columns.Add(_Col_wIOUOutstandingF);
                    _GridView.Columns.Add(_Col_wIOUOutstandingY);
                    _GridView.Columns.Add(_Col_wPenalty);
                    _GridView.Columns.Add(_Col_wResponse);
                    _GridView.Columns.Add(_Col_wSolution);
                    _GridView.Columns.Add(_Col_wSolutionExpDate);
                    _GridView.Columns.Add(_Col_wAppointmentStatus);
                    _GridView.Columns.Add(_Col_wRemark);
                    _GridView.Columns.Add(_Col_wLabel_Display);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    GetCreditControlAgentContactHistoryV2Rp __PopupAgentContentMthordAndMeetingHistoryRp =
                      _repository.GetCreditControlAgentContactHistoryV2(new GetCreditControlAgentContactHistoryV2Rt() {
                          pAgentCodeIn = _SelectedAgentCodeIn,
                          pIncludeSubsidiary = 'N'
                         , pIsAll = 'Y'
                      });
                    if (__PopupAgentContentMthordAndMeetingHistoryRp.wLst.Where(q => q.wResponse != "").Count() > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupAgentContentMthordAndMeetingHistoryRp.wLst.Where(q => q.wResponse != "")),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    #endregion "ContactMthordAndMeetingHistory"
                    break;


                case "NoticeHistory":
                    #region "NoticeHistory"
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wNotice);
                    _GridView.Columns.Add(_Col_wUpdByCName);

                    GetCreditControlNotice_ByAgentCodeInRp __PopupGetCreditControlNotice_ByAgentCodeInRp =
                      _repository.GetCreditControlNotice_ByAgentCodeIn(new GetCreditControlNotice_ByAgentCodeInRt() {
                          pAgentCodeIn = _SelectedAgentCodeIn,
                          pIsAll = 'Y'
                      });

                    if (__PopupGetCreditControlNotice_ByAgentCodeInRp.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupGetCreditControlNotice_ByAgentCodeInRp.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    #endregion "NoticeHistory"
                    break;


                case "PenaltyProblemeHistory":
                    #region "PenaltyProblemeHistory"
                    _GridView.Columns.Add(_Col_wDate);
                    _GridView.Columns.Add(_Col_wPenaltyProblem);
                    _GridView.Columns.Add(_Col_wPenaltyRemark);

                    GetCreditControlPenaltyProblem_ByAgentCodeInRp __PopupPenaltyProblemRp =
                      _repository.GetCreditControlPenaltyProblem_ByAgentCodeIn(new GetCreditControlPenaltyProblem_ByAgentCodeInRt() {
                          pAgentCodeIn = _SelectedAgentCodeIn,
                          pIsAll = 'Y'
                      });

                    if (__PopupPenaltyProblemRp.wRecordCount > 0) {
                        CreatePopup_List(new PopupListModel() {
                            pView = _GridView,
                            pDataSet = new List<object>(__PopupPenaltyProblemRp.wLst),
                            pTitle = Lang.txtDetailInfo
                        });
                    }
                    #endregion "PenaltyProblemeHistory"
                    break;

                case "AssessHistory":
                    if (!string.IsNullOrEmpty(_SelectedAgentCodeIn)) {
                        CreatePopup(typeof(CCAgentAssessHistoryV2View), "CCLst_AssessHistoryV2", new AgentCreditControlModel() { bAgentCodeIn = _SelectedAgentCodeIn }, true);
                    }
                    break;
            }
        }


        //public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
        //    switch (pFunctionCd) {
        //        case ViewModelCode.CREDITCONTROL_CONTACT:
        //        case ViewModelCode.CREDITCONTROLLSTV2:
        //            if (pRtnType == PopupResultType.Success) {
        //                //介面有RECORD
        //                if (CreditControlAgent != null) {
        //                    //相同AGENT
        //                    if (CreditControlAgent.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
        //                        Load_ContactHistory(((ModelBase)pRtn).bAgentCodeIn);
        //                    }
        //                }
        //            }
        //            break;

        //        case ViewModelCode.CREDITCONTROL_NOTICE:
        //            if (pRtnType == PopupResultType.Success) {
        //                //介面有RECORD
        //                if (CreditControlAgent != null) {
        //                    //相同AGENT
        //                    if (CreditControlAgent.wAgentCodeIn == ((ModelBase)pRtn).bAgentCodeIn) {
        //                        Load_NoticeHistory(((ModelBase)pRtn).bAgentCodeIn);
        //                    }
        //                }
        //            }
        //            break;
        //    }

        //    base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        //}
    }
}