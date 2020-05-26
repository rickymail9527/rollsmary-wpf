using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace CRM.Booking.ViewModel {
    public class CashTransferRefundLstViewModel : ViewModelBase {

        #region PRIVATE VARIABLES
        private string __nonceGuid = Guid.NewGuid().ToString();
        private string __refNo;
        private string __inAgentCodeIn;
        private string __outAgentCodeIn;
        private DateTime? __crtFmDate;
        private DateTime? __crtToDate;
        private string __cashTransferRefNo;
        private DateTime? __transferFmDate;
        private DateTime? __transferToDate;
        private string __status;
        private string __guid;

        private readonly IBookingRepository __repository = new BookingRepository();

        private Visibility _VisShowSetting;
        public Visibility VisShowSetting { get { return _VisShowSetting; } set { Set(() => VisShowSetting, ref _VisShowSetting, value); } }

        #endregion PRIVATE VARIABLES

        #region PROPERTY
        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 10, PageNum = 1 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageSize):
                                this.FilterButton_Click();
                                break;
                            case nameof(__pageVM.PageNum):
                                this.LoadData();
                                break;
                            default:
                                break;
                        }
                    };

                }

                return __pageVM;
            }
        }

        private DataList<GetCashTransferRefundLstResult> __cashTransferRefundLstData;
        public DataList<GetCashTransferRefundLstResult> CashTransferRefundLstData {
            get { return __cashTransferRefundLstData; }
            set { Set(() => CashTransferRefundLstData, ref __cashTransferRefundLstData, value); }
        }

        private ObservableCollection<FilterModelV2> __filterLst;
        public ObservableCollection<FilterModelV2> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModelV2>()); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst ?? (__statusLst = new ObservableCollection<Option>()); }
        }
        #endregion PROPERTY

        #region Commands
        private RelayCommand<string> __Base_PopPageCommand;
        private object obj;

        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }

        public RelayCommand<object> SettingCommand { get; set; }
        public RelayCommand<object> FilterCommand { get; set; }
        public RelayCommand<object> ProcessRefundCommand { get; set; }
        public RelayCommand<object> ConfirmRefundCommand { get; set; }
        public RelayCommand<object> CancelRefundCommand { get; set; }



        //private ICommand __sortCommand;
        //public ICommand SortCommand {
        //    get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        //}
        #endregion Commands

        #region CONSTRUCTOR
        public CashTransferRefundLstViewModel() {
            this.InitialDefaultFilter();
            FilterCommand = new RelayCommand<object>((param) => FilterButton_Click());
            SettingCommand = new RelayCommand<object>((param) => OnSettingCommand());
            ProcessRefundCommand = new RelayCommand<object>((param) => OnProcessRefundCommand(param, "PROCESS"));
            ConfirmRefundCommand = new RelayCommand<object>((param) => OnProcessRefundCommand(param, "CONFIRM"));
            CancelRefundCommand = new RelayCommand<object>((param) => OnProcessRefundCommand(param, "CANCEL"));

            this.LoadStatusLst();
        }
        #endregion CONSTRUCTOR

        #region OVERRIDE FUNCTIONS
        public override void Preload() {
            base.Preload();
            //var param = ((ModelBase)ParamIn);
            //var recType = param.bType;

            LoadData();
        }
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            var selectedRow = (GetCashTransferRefundLstResult)pParam.bData;
            switch (pActionType) {
                case "PROCESS":
                    SetCashTransferRefund(selectedRow, "PROCESS");
                    break;
                case "CONFIRM":
                    ConfirmCashTransferRefund(selectedRow);
                    break;
                case "CANCEL":
                    SetCashTransferRefund(selectedRow, "CANCEL");
                    break;
            }
        }

        public override void Run_AddCommand() {
            //base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            //base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            //base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CASHTRANSFERREFUNDLST;
            ModuleTitle = "CASHTRANSFERREFUNDLST";
            TitleName = Lang.typeCASHTRANSFERREFUNDLST_Core;
            base.Set_ViewModel();

        }
        #endregion OVERRIDE

        #region FILTER
        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModelV2("RefNo", FilterTypeV2.TextBox, 0) { Title = Lang.txtCashTransferRefundRefNo, IsManual = false, IsKeyVisible = false, StringFormat = "pRefNo=\"{0}\"" });
            this.FilterLst.Add(new FilterModelV2("InAgentCodeIn", FilterTypeV2.TextBox, 1) { Title = Lang.txtAgentCodeInTitle, IsManual = false, IsKeyVisible = false, StringFormat = "pInAgentCodeIn=\"{0}\"" });
            this.FilterLst.Add(new FilterModelV2("CrtDt", FilterTypeV2.Date, 2) { Title = Lang.txtQueryCrtDt, IsManual = false, DateType = DateTypeV2.Range, StringFormat = "pCrtFmDate=\"{0}\" pCrtToDate=\"{0}\"" });
            this.FilterLst.Add(new FilterModelV2("CashTransferRefNo", FilterTypeV2.TextBox, 3) { Title = Lang.txtCashTransferRelatedRefNo, IsManual = false, IsKeyVisible = false, StringFormat = "pCashTransferRefNo=\"{0}\"" });
            this.FilterLst.Add(new FilterModelV2("DebitDt", FilterTypeV2.Date, 4) { Title = Lang.txtCashTransferDebitDt, IsManual = false, DateType = DateTypeV2.Range, StringFormat = "pTransferFmDate=\"{0}\" pTransferToDate=\"{0}\"" });
            this.FilterLst.Add(new FilterModelV2("Status", FilterTypeV2.ComboBox, 5) { Title = Lang.txtStatusTitle, OptionType = OptionType.keyID, IsManual = false, StringFormat = "pStatus=\"{0}\"" });
            this.FilterLst.Add(new FilterModelV2("OutAgentCodeIn", FilterTypeV2.TextBox, 6) { Title = Lang.txtOutAgentCodeIn, IsManual = false, IsKeyVisible = false, StringFormat = "pOutAgentCodeIn=\"{0}\"" });
        }

        #endregion FILTER

        #region PUBLIC FUNCTIONS




        #endregion PUBLIC FUNCTIONS

        #region PRIVATE FUNCTIONS 

        private void LoadStatusLst() {
            var statusLst = Helper.OptionLst.CashTransferRefundStatusLst.Get();
            this.StatusLst.Clear();
            this.StatusLst.AddRange(statusLst);

            var filter = this.FilterLst.FirstOrDefault(item => item.Name == "Status");
            if (filter != null) {
                var list = new List<Option>(statusLst.Select(item => new Option { Key = item.Key, Title = item.Title }));
                list.Insert(0, new Option { Key = string.Empty, Title = string.Empty });
                filter.ItemLst = new ReadOnlyCollection<Option>(list);
            }
        }

        //private void Sort(object param) {
        //    if(param != null) {
        //        var propertyName = (string)param.GetType().GetProperty("PropertyName").GetValue(param);
        //        var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);
        //        this.Sort(propertyName, direction);
        //    }
        //}

        //private void Sort(string propertyName, ListSortDirection direction) {
        //    if (!string.IsNullOrWhiteSpace(propertyName)) {
        //        if (direction == ListSortDirection.Ascending) {

        //        }
        //    }
        //}
        private async void LoadData() {
            IsBusy = true;
            try {
                GetCashTransferRefundLstRt _rt = new GetCashTransferRefundLstRt() {
                    pRefNo = __refNo,
                    pInAgentCodeIn = __inAgentCodeIn,
                    pOutAgentCodeIn = __outAgentCodeIn,
                    pCrtFmDate = __crtFmDate,
                    pCrtToDate = __crtToDate,
                    pCashTransferRefNo = __cashTransferRefNo,
                    pTransferFmDate = __transferFmDate,
                    pTransferToDate = __transferToDate,
                    pStatus = __status,
                    bPageNum = this.PageVM.PageNum,
                    bPageSize = this.PageVM.PageSize,
                };

                GetCashTransferRefundLstRp _u = await Task.Factory.StartNew(() => __repository.GetCashTransferRefundLst(_rt));
                CashTransferRefundLstData = new DataList<GetCashTransferRefundLstResult>();

                if (_u.msg == "OK") {
                    if (_u.wLst?.Length > 0) {
                        List<GetCashTransferRefundLstResult> _lst = _u.wLst.ToList();
                        CashTransferRefundLstData = new DataList<GetCashTransferRefundLstResult>(_lst);
                        foreach (var info in CashTransferRefundLstData) {
                            switch (info.wStatus) {
                                case 'P':
                                    info.wIsForProcessing = true;
                                    break;
                                case 'A':
                                    info.wHasProcessed = true;
                                    break;
                            }
                        }
                        __pageVM.TotalRecord = CashTransferRefundLstData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        __pageVM.TotalRecord = 0;
                        if (CashTransferRefundLstData != null)
                            CashTransferRefundLstData.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void FilterButton_Click() {
            var filterLst = this.FilterLst;
            foreach (var item in filterLst) {

                switch (item.Name) {
                    case "RefNo":
                        __refNo = item.Text ?? item.Text;
                        break;
                    case "InAgentCodeIn":
                        __inAgentCodeIn = item.Text ?? item.Text;
                        break;
                    case "CrtDt":
                        if (item.StartDate == null && item.EndDate == null) {
                            __crtFmDate = null;
                        } else if (item.StartDate.HasValue && item.EndDate == null) {
                            __crtFmDate = item.StartDate;
                            __crtToDate = null;
                        } else if (item.StartDate == null && item.EndDate.HasValue) {
                            __crtFmDate = null;
                            __crtToDate = item.EndDate.Value.Date.AddDays(1);
                        } else {
                            __crtFmDate = item.StartDate;
                            __crtToDate = item.EndDate.Value.Date.AddDays(1);
                        }
                        break;
                    case "CashTransferRefNo":
                        __cashTransferRefNo = item.Text ?? item.Text;
                        break;
                    case "DebitDt":
                        if (item.StartDate == null && item.EndDate == null) {
                            __transferFmDate = null;
                            __transferToDate = null;
                        } else if (item.StartDate.HasValue && item.EndDate == null) {
                            __transferFmDate = item.StartDate;
                            __transferToDate = null;
                        } else if (item.StartDate == null && item.EndDate.HasValue) {
                            __transferFmDate = null;
                            __transferToDate = item.EndDate.Value.Date.AddDays(1);
                        } else {
                            __transferFmDate = item.StartDate;
                            __transferToDate = item.EndDate.Value.Date.AddDays(1);
                        }
                        break;
                    case "Status":
                        if (item.SelectedItem != null) {
                            __status = item.SelectedItem.Key.ToString();
                        } else {
                            __status = null;
                        }
                        break;
                    case "OutAgentCodeIn":
                        __outAgentCodeIn = item.Text ?? item.Text;
                        break;
                }

            }
            this.PageVM.PageNum = 1;
        }

        private void OnSettingCommand() {

            CreatePopup("RollsMary.Master.dll", "RollsMary.Master.View.EditableLookUpItemLstCefView", "",
                                new ModelBase {
                                    bType = "CASH_TRANSFER_REFUND",
                                },
                                true, ActionType.INSERT, true, false);
        }

        private void OnProcessRefundCommand(object param, string caseType) {
            var selectedRow = param as GetCashTransferRefundLstResult;
            //var changedList = Utils.CastWithPropertyNames<GetCashTransferRefund_RefNoResult>(selectedRow);

            switch (caseType) {
                case "PROCESS":
                    Check_ActionCodeProcess("PROCESS", new ModelBase { bFunctionCd = ViewModelCode.CASHTRANSFERREFUNDLST, bData = selectedRow, bType = "PROCESS" }, "CASHTRANSFERREFUNDLST", null); ;
                    break;
                case "CONFIRM":
                    Check_ActionCodeProcess("CONFIRM", new ModelBase { bFunctionCd = ViewModelCode.CASHTRANSFERREFUNDLST, bData = selectedRow, bType = "CONFIRM" }, "CASHTRANSFERREFUNDLST", null); ;
                    break;
                case "CANCEL":
                    Check_ActionCodeProcess("CANCEL", new ModelBase { bFunctionCd = ViewModelCode.CASHTRANSFERREFUNDLST, bData = selectedRow, bType = "CANCEL" }, "CASHTRANSFERREFUNDLST", null); ;
                    break;
            }
        }

        private async void ConfirmCashTransferRefund(GetCashTransferRefundLstResult pRecord) {
            IsBusy = true;
            try {

                SetCashTransferRefundExchangeRt _rt = new SetCashTransferRefundExchangeRt {
                    pRowID = pRecord.RowID,
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bMainCageCodeIn = LoginInfo.wCageMainCodeIn,
                    pCompNo = LoginInfo.wCompNo,
                    bCageCodeIn = LoginInfo.wCageCodeIn,
                    bNonceToken = __nonceGuid,
                    pUpdBy = this.UpdateUserRid.GetValueOrDefault(0),
                };


                SetCashTransferRefundExchangeRp _u = await Task.Factory.StartNew(() => __repository.SetCashTransferRefundExchange(_rt));
                if (_u.msg.Equals("OK")) {
                    List<SetCashTransferRefundExchangeResult> _lst = _u.wLst.ToList();
                    var confirmedResponse = new DataList<SetCashTransferRefundExchangeResult>(_lst);
                    foreach (var info in confirmedResponse) {
                        __guid = info.wGuid;
                    }
                    if (!String.IsNullOrEmpty(__guid)) {
                        SendExchangeSMS(__guid, "CashTransferRefundLstViewModel");
                    }
                    this.LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + '\n' + _u.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void SetCashTransferRefund(GetCashTransferRefundLstResult pRecord, string caseType) {
            IsBusy = true;

            List<SetProcessCashTransferRefund> _rtList = new List<SetProcessCashTransferRefund>();
            var newRt = pRecord.CastWithPropertyNames<SetProcessCashTransferRefund>();

            try {
                switch (caseType) {
                    case "PROCESS":
                        newRt.wStatus = 'A';
                        break;
                    case "CANCEL":
                        newRt.wStatus = 'T';
                        break;
                }

                newRt.wUpdBy = this.UpdateUserRid.GetValueOrDefault(0);

                newRt.RecordState = "U";
                _rtList.Add(newRt);

                SetProcessCashTransferRefundRt _rt = new SetProcessCashTransferRefundRt {
                    pLst = _rtList.ToArray(),
                    bMainCompNo = LoginInfo.wCompMainNo,
                    bNonceToken = __nonceGuid,
                };


                SetProcessCashTransferRefundRp _u = await Task.Factory.StartNew(() => __repository.SetProcessCashTransferRefund(_rt));

                if (_u.msg.Equals("OK")) {
                    this.LoadData();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + '\n' + _u.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion PRIVATE FUNCTIONS
    }
}

