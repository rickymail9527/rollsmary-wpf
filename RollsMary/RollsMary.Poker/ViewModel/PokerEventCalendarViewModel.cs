using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Poker.Model;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View;
using RollsMary.Poker.View.Popup;
using RollsMary.Share.CRM.Controls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    public class PokerEventCalendarViewModel : MvvmObserver {
        private BackgroundWorker __bgWorker;
        private IPokerRepository __repository;

        private string __calendarType;

        // 日曆顯示的年
        private int __year;
        public int Year {
            get { return __year; }
            set { this.SetValue(ref __year, value); }
        }

        // 日曆顯示的月
        private int __month;
        public int Month {
            get { return __month; }
            set { this.SetValue(ref __month, value); }
        }

        // 日曆揀中的日期
        private DateTime __selectedDate;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set {
                this.SetValue(ref __selectedDate, value);
                PokerPlayerList.Clear();
                PokerTranLstWithProvisionalFilterByDate = new DataList<GetPokerTranLstWithProvisionalResult>(PokerTranLstWithProvisional.Where(q => q.PokerDate == SelectedDate).ToList());
            }
        }

        // 日曆行程安排
        // Calendar_ItemsChanged事件中修改，ReadOnly
        private ReadOnlyObservableCollection<CalendarItem> __calendarDateLst;
        public ReadOnlyObservableCollection<CalendarItem> CalendarDateLst {
            get { return __calendarDateLst; }
        }

        public PokerEventCalendarViewModel() {
            this.__repository = new PokerRepository();
            ChkAllCommand = new RelayCommand<bool>(ChkAllRecord);

        }

        public override void Set_ViewModel() {
            this.FunctionCd = "POKEREVENT";

            base.Set_ViewModel();
        }

        private int _wCompNo = 0;
        public int wCompNo {
            get { return _wCompNo; }
            set {
                Set(() => wCompNo, ref _wCompNo, value);
            }
        }

        private string _wCurrCode = string.Empty;
        public string wCurrCode {
            get { return _wCurrCode; }
            set {
                Set(() => wCurrCode, ref _wCurrCode, value);
            }
        }

        private string _wRecStage = string.Empty;
        public string wRecStage {
            get { return _wRecStage; }
            set {
                Set(() => wRecStage, ref _wRecStage, value);
            }
        }


        private DataList<GetPokerTranLstWithProvisionalResult> _PokerTranLstWithProvisional = new DataList<GetPokerTranLstWithProvisionalResult>();
        public DataList<GetPokerTranLstWithProvisionalResult> PokerTranLstWithProvisional {
            get { return _PokerTranLstWithProvisional; }
            set {
                Set(() => PokerTranLstWithProvisional, ref _PokerTranLstWithProvisional, value);
            }
        }



        private DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> _allPokerTranPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>();
        public DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> allPokerTranPlayerList {
            get { return _allPokerTranPlayerList; }
            set {
                Set(() => allPokerTranPlayerList, ref _allPokerTranPlayerList, value);
            }
        }




        private DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> _PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>();
        public DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> PokerPlayerList {
            get { return _PokerPlayerList; }
            set {
                Set(() => PokerPlayerList, ref _PokerPlayerList, value);
            }
        }




        private DataList<GetPokerTranLstWithProvisionalResult> _PokerTranLstWithProvisionalFilterByDate = new DataList<GetPokerTranLstWithProvisionalResult>();
        public DataList<GetPokerTranLstWithProvisionalResult> PokerTranLstWithProvisionalFilterByDate {
            get { return _PokerTranLstWithProvisionalFilterByDate; }
            set {
                Set(() => PokerTranLstWithProvisionalFilterByDate, ref _PokerTranLstWithProvisionalFilterByDate, value);
            }
        }

        private GetPokerTranLstWithProvisionalResult __PokerTranData = new GetPokerTranLstWithProvisionalResult();
        public GetPokerTranLstWithProvisionalResult PokerTranData {
            get { return __PokerTranData; }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);
                if (PokerTranData != null) {
                    if (PokerTranData.PokerTranRID != 0) {
                        GetPlayerList(PokerTranData.PokerTranRID);
                    } else {
                        GetPlayerListWithProvisional(PokerTranData.PokerDate, PokerTranData.PokerBetLimitSetRID);
                    }
                }
            }
        }

        private int GetPlayerList(long PokerTranRID) {
            try {

                if (allPokerTranPlayerList.Count > 0) {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>(allPokerTranPlayerList.Where(w => w.PokerTranRID == PokerTranRID));
                } else {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>();
                }

            } catch (System.Exception) {

            } finally {
            }
            return PokerPlayerList.Count(); ;
        }

        private int GetPlayerListWithProvisional(DateTime PokerDate, long PokerBetLimitRID) {
            try {

                if (allPokerTranPlayerList.Count > 0) {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>(allPokerTranPlayerList.Where(w => w.PokerDate == PokerDate && w.PokerBetLimitRID == PokerBetLimitRID));
                } else {
                    PokerPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>();
                }

            } catch (System.Exception) {

            } finally {
            }
            return PokerPlayerList.Count(); ;
        }





        // Popup PokerEventDtlView
        public void ShowBirthdayDaily(DateTime PokerDate, Type TargetType, Grid Parent, long PokerTranRID) {
            Parent.Children.Add(Activator.CreateInstance(TargetType, PokerDate, this.__calendarType, PokerTranRID) as FrameworkElement);
        }

        // Loaded Event會觸發一次ItemsChanged
        public void Calendar_ItemsChanged(ReadOnlyObservableCollection<CalendarItem> newCalendarDateLst) {
            if (newCalendarDateLst == null) return;

            this.__calendarDateLst = newCalendarDateLst;

            // 獲取每個月的1號，計算日曆年、月
            var _firstDayOfMonth = this.CalendarDateLst.OrderBy(item => item.Date).First(item => item.Date.Day == 1);
            this.Year = _firstDayOfMonth.Date.Year;
            this.Month = _firstDayOfMonth.Date.Month;



            foreach (var item in this.CalendarDateLst) {
                item.Schedule = new PokerEventCalendarModel {
                    TotalPlayer_1 = 0,
                    TotalPlayer_2 = 0,
                    TotalPlayer_3 = 0,
                    PlayerRecStage_1 = "",
                    PlayerRecStage_2 = "",
                    PlayerRecStage_3 = "",
                    TotalPokerTran = 0,
                    VisLabel_1 = Visibility.Collapsed,
                    VisLabel_2 = Visibility.Collapsed,
                    VisLabel_3 = Visibility.Collapsed,
                    VisLabel_4 = Visibility.Collapsed,
                    LabelColor_1 = "",
                    LabelColor_2 = "",
                    LabelColor_3 = ""
                };
            }

            this.LoadData();
            if (PokerPlayerList != null) {
                PokerPlayerList.Clear();
            }
        }

        #region Load Data
        public async void LoadData() {

            this.IsBusy = true;

            if (this.CalendarDateLst?.Count > 0) {
                DateTime _startDate = this.CalendarDateLst.Min(item => item.Date).Date;
                DateTime _endDate = this.CalendarDateLst.Max(item => item.Date).Date;

                GetPokerTranLstWithProvisionalRt _rt = new GetPokerTranLstWithProvisionalRt() {
                    pCompNo = wCompNo,
                    pFromDate = _startDate,
                    pToDate = _endDate,
                    pCurrCode = wCurrCode,
                    pRecStage = wRecStage,
                    pTableCodeIn = ""
                };


                GetPokerTranAgentLstWithProvisionalbyFilterRt AgentLstRt = new GetPokerTranAgentLstWithProvisionalbyFilterRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = 0,
                    pFromDate = _startDate,
                    pToDate = _endDate,
                    pCurrCode = "",
                    pRecStage = "",
                    pTableCodeIn = ""
                };

                //GetPokerProvisionalAgentLstByDateRt ProvisionalAgentLstRt = new GetPokerProvisionalAgentLstByDateRt() {

                //    pFromDate = _startDate,
                //    pToDate = _endDate,
                //    pPokerBetLimitRID = 0
                //};

                //GetPokerTranLstRp _rtn = __repository.GetPokerTranLst(_rt);

                //GetPokerTranLstRp _rtn = __repository.GetPokerTranLst(_rt);

                var _Task_GetPokerTranLstWithProvisional = Task.Run(() => __repository.GetPokerTranLstWithProvisionalAsync(_rt));
                var _Task_GetPokerTranAgentLst = Task.Run(() => __repository.GetPokerTranAgentLstWithProvisionalbyFilterAsync(AgentLstRt));
                //   var _Task_GetPokerProvisionalAgentLstByDate = Task.Run(() => __repository.GetPokerProvisionalAgentLstByDateAsync(ProvisionalAgentLstRt));



                await Task.WhenAll(_Task_GetPokerTranLstWithProvisional, _Task_GetPokerTranAgentLst);
                if (_Task_GetPokerTranLstWithProvisional.Result.wRecordCount > 0) {
                    PokerTranLstWithProvisional = new DataList<GetPokerTranLstWithProvisionalResult>(_Task_GetPokerTranLstWithProvisional.Result.wLst);
                } else {
                    PokerTranLstWithProvisional = new DataList<GetPokerTranLstWithProvisionalResult>();
                }


                if (_Task_GetPokerTranAgentLst.Result.wRecordCount > 0) {
                    allPokerTranPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>(_Task_GetPokerTranAgentLst.Result.wLst);

                } else {
                    allPokerTranPlayerList = new DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult>();
                }

                if (PokerTranLstWithProvisional.Count() > 0) {
                    foreach (GetPokerTranLstWithProvisionalResult item in PokerTranLstWithProvisional) {
                        if (item.PokerTranRID != 0) {
                            item.TotalPlayer = GetPlayerList(item.PokerTranRID);
                        } else {
                            item.TotalPlayer = GetPlayerListWithProvisional(item.PokerDate, item.PokerBetLimitSetRID);
                        }
                    }
                }

                LoadPokerTranLstCallback(PokerTranLstWithProvisional, allPokerTranPlayerList);
            }

            this.IsBusy = false;
        }



        private void LoadPokerTranLstCallback(DataList<GetPokerTranLstWithProvisionalResult> rtnPokerTran, DataList<GetPokerTranAgentLstWithProvisionalbyFilterResult> rtnPokerPlayer) {
            if (rtnPokerTran.Count > 0) {

                foreach (var item in this.CalendarDateLst) {
                    var _lst = rtnPokerTran.Where((q => q.PokerDate == item.Date)) ?? new GetPokerTranLstWithProvisionalResult[0];
                    int? __totalPlayer_1 = 0;
                    int? __totalPlayer_2 = 0;
                    int? __totalPlayer_3 = 0;
                    string __playerRecStage_1 = "";
                    string __PlayerRecStage_2 = "";
                    string __playerRecStage_3 = "";
                    int? __totalPokerTran = 0;
                    int? __totalHidePokerTran = 0;
                    Visibility __visLabel_1 = Visibility.Collapsed;
                    Visibility __visLabel_2 = Visibility.Collapsed;
                    Visibility __visLabel_3 = Visibility.Collapsed;
                    Visibility __visLabel_4 = Visibility.Collapsed;
                    string __labelColor_1 = "";
                    string __labelColor_2 = "";
                    string __labelColor_3 = "";

                    __totalPokerTran = _lst.Count();
                    __totalHidePokerTran = _lst.Count() - 3;

                    if (_lst.Count() > 0 && _lst.ToArray()[0] != null) {
                        __playerRecStage_1 = _lst.ToArray()[0].RecStage;
                        if (_lst.ToArray()[0].PokerTranRID != 0) {
                            __totalPlayer_1 = GetPlayerList(_lst.ToArray()[0].PokerTranRID);
                        } else {
                            __totalPlayer_1 = GetPlayerListWithProvisional(_lst.ToArray()[0].PokerDate, _lst.ToArray()[0].PokerBetLimitSetRID);
                        }

                        __visLabel_1 = Visibility.Visible;
                        if (_lst.ToArray()[0].RecStage == "OPEN") {
                            __playerRecStage_1 = "進行";
                            __labelColor_1 = "#74AD31";
                        } else if (_lst.ToArray()[0].RecStage == "PENDING") {
                            __playerRecStage_1 = "設定";
                            __labelColor_1 = "#009BE5";
                        } else if (_lst.ToArray()[0].RecStage == "FINISHED") {
                            __playerRecStage_1 = "完結";
                            __labelColor_1 = "#666666";
                        } else {
                            __playerRecStage_1 = "需求";
                            __labelColor_1 = "#CCCCCC";
                        }

                    }

                    if (_lst.Count() > 1 && _lst.ToArray()[1] != null) {
                        __PlayerRecStage_2 = _lst.ToArray()[1].RecStage;

                        if (_lst.ToArray()[1].PokerTranRID != 0) {
                            __totalPlayer_2 = GetPlayerList(_lst.ToArray()[1].PokerTranRID);
                        } else {
                            __totalPlayer_2 = GetPlayerListWithProvisional(_lst.ToArray()[1].PokerDate, _lst.ToArray()[1].PokerBetLimitSetRID);
                        }

                        __visLabel_2 = Visibility.Visible;
                        if (_lst.ToArray()[1].RecStage == "OPEN") {
                            __PlayerRecStage_2 = "進行";
                            __labelColor_2 = "#74AD31";
                        } else if (_lst.ToArray()[1].RecStage == "PENDING") {
                            __PlayerRecStage_2 = "設定";
                            __labelColor_2 = "#009BE5";
                        } else if (_lst.ToArray()[1].RecStage == "FINISHED") {
                            __PlayerRecStage_2 = "完結";
                            __labelColor_2 = "#666666";
                        } else {
                            __playerRecStage_1 = "需求";
                            __labelColor_2 = "#CCCCCC";
                        }

                    }

                    if (_lst.Count() > 2 && _lst.ToArray()[2] != null) {
                        __playerRecStage_3 = _lst.ToArray()[2].RecStage;

                        if (_lst.ToArray()[2].PokerTranRID != 0) {
                            __totalPlayer_3 = GetPlayerList(_lst.ToArray()[2].PokerTranRID);
                        } else {
                            __totalPlayer_3 = GetPlayerListWithProvisional(_lst.ToArray()[2].PokerDate, _lst.ToArray()[2].PokerBetLimitSetRID);
                        }

                        __visLabel_3 = Visibility.Visible;
                        if (_lst.ToArray()[2].RecStage == "OPEN") {
                            __playerRecStage_3 = "進行";
                            __labelColor_3 = "#74AD31";
                        } else if (_lst.ToArray()[2].RecStage == "PENDING") {
                            __playerRecStage_3 = "設定";
                            __labelColor_3 = "#009BE5";
                        } else if (_lst.ToArray()[2].RecStage == "FINISHED") {
                            __playerRecStage_3 = "完結";
                            __labelColor_3 = "#666666";
                        } else {
                            __playerRecStage_3 = "需求";
                            __labelColor_3 = "#CCCCCC";
                        }

                    }

                    if (_lst.Count() > 3) {
                        __visLabel_4 = Visibility.Visible;
                    }


                    item.Schedule = new PokerEventCalendarModel {

                        TotalPlayer_1 = __totalPlayer_1,
                        TotalPlayer_2 = __totalPlayer_2,
                        TotalPlayer_3 = __totalPlayer_3,
                        PlayerRecStage_1 = __playerRecStage_1,
                        PlayerRecStage_2 = __PlayerRecStage_2,
                        PlayerRecStage_3 = __playerRecStage_3,
                        TotalPokerTran = __totalPokerTran,
                        TotalHidePokerTran = __totalHidePokerTran,
                        VisLabel_1 = __visLabel_1,
                        VisLabel_2 = __visLabel_2,
                        VisLabel_3 = __visLabel_3,
                        VisLabel_4 = __visLabel_4,
                        LabelColor_1 = __labelColor_1,
                        LabelColor_2 = __labelColor_2,
                        LabelColor_3 = __labelColor_3

                    };
                }
            }
        }
        #endregion
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        private void EditData(object pRecord) {
            GetPokerTranLstResult GetPokerTranLstData = pRecord as GetPokerTranLstResult;
            ModelBase _param = new ModelBase() { bData = GetPokerTranLstData, bActionType = ActionType.EDIT, bFunctionCd = ViewModelCode.POKERDTL, bRowID = PokerTranData.PokerTranRID };

            CreatePage(typeof(PokerDtlView).Module.Name, typeof(PokerDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
        }





        private ICommand __AddToExistedEventCommand;
        public ICommand AddToExistedEventCommand {
            get {
                if (__AddToExistedEventCommand == null) {
                    __AddToExistedEventCommand = new RelayCommand<object>((param) => AddToExistedEvent());
                }
                return __AddToExistedEventCommand;
            }
        }

        private ICommand __AddToNewEventCommand;
        public ICommand AddToNewEventCommand {
            get {
                if (__AddToNewEventCommand == null) {
                    __AddToNewEventCommand = new RelayCommand<object>((param) => AddToNewEvent());
                }
                return __AddToNewEventCommand;
            }
        }

        private ICommand __ChangeDateCommand;
        public ICommand ChangeDateCommand {
            get {
                if (__ChangeDateCommand == null) {
                    __ChangeDateCommand = new RelayCommand<object>((param) => ChangeDate());
                }
                return __ChangeDateCommand;
            }
        }

        private void AddToExistedEvent() {

            ModelBase _param = new ModelBase() {

                bData = (PokerPlayerList != null && PokerPlayerList.Count() > 0) ? PokerPlayerList.Where(q => q.Confirm).ToList() : null,
                bFunctionCd = ViewModelCode.POKEREVENTDTL,
                bType = "AddToExistedEvent"

            };
            CreatePopup(typeof(PopupPokerEventDtlView), _param.bFunctionCd, _param, true);

        }

        private void AddToNewEvent() {

            ModelBase _param = new ModelBase() {

                bData = (PokerPlayerList != null && PokerPlayerList.Count() > 0) ? PokerPlayerList.Where(q => q.Confirm).ToList() : null,
                bFunctionCd = ViewModelCode.POKEREVENTDTL,
                bRowID = PokerTranData.PokerBetLimitSetRID,
                bType = "AddToNewEvent"

            };
            CreatePopup(typeof(PopupPokerEventDtlView), _param.bFunctionCd, _param, true);

        }

        private void ChangeDate() {

            ModelBase _param = new ModelBase() {

                bData = (PokerPlayerList != null && PokerPlayerList.Count() > 0) ? PokerPlayerList.Where(q => q.Confirm).ToList() : null,
                bFunctionCd = ViewModelCode.POKEREVENTDTL,
                bType = "ChangeDate"

            };
            CreatePopup(typeof(PopupPokerEventDtlView), _param.bFunctionCd, _param, true);

        }



        public ICommand ChkAllCommand { get; set; }

        //cbCheck_Click
        private ICommand __ChkCommand;

        public ICommand ChkCommand {
            get {
                if (__ChkCommand == null) {
                    __ChkCommand = new RelayCommand<object>((param) => ChkRecord((GetPokerTranAgentLstWithProvisionalbyFilterResult)param));
                }
                return __ChkCommand;
            }
        }

        private void ChkRecord(GetPokerTranAgentLstWithProvisionalbyFilterResult pItem) {

        }


        private void ChkAllRecord(bool flag) {
            if (PokerPlayerList != null && PokerPlayerList.Count > 0) {
                foreach (GetPokerTranAgentLstWithProvisionalbyFilterResult obj in PokerPlayerList) {
                    obj.Confirm = flag;
                }
            }
        }

        private void Call_AddPokerPlayer() {

            ModelBase _param = new ModelBase() {
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.POKEREVENTDTL,

            };
            CreatePopup(typeof(PopupPokerEventDtlView), _param.bFunctionCd, _param, true);

        }


        public void SetCalendarFilter(int CompNo, string CurrCode, string RecStage) {
            wCompNo = CompNo;
            wCurrCode = CurrCode;
            wRecStage = RecStage;
        }
    }
}
