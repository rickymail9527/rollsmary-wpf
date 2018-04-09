using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
using CRM.Share.Global.Constants;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper.Report;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Booking.ViewModel {
    class UpdateFerryHelicopterTicketsCostLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UpdateFerryHelicopterTicketsCostLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private char? __statusKey = ' ';
        private DateTime? __endDateKey;
        private DateTime? __startDateKey;
        private IBookingRepository __repository;
        private string __classCdKey;
        private string __routeKey;
        private string __ticketTypeKey = string.Empty;
        #endregion private properties

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 100;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public UpdateFerryHelicopterTicketsCostLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UPDATETICKETCOSTS;
            ModuleTitle = "UPDATETICKETCOSTS";
            TitleName = Lang.typeUPDATEFERRYHELICOPTERTICKETSCOSTLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            GetFilterResult(true);
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetUpdateFerryHelicopterTicketsCostResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        private DataList<Option> __routeLst;
        public DataList<Option> RouteLst {
            get { return __routeLst; }
            set {
                Set(() => RouteLst, ref __routeLst, value);
            }
        }

        private DataList<Option> __classCdLst;
        public DataList<Option> ClassCdLst {
            get { return __classCdLst; }
            set {
                Set(() => ClassCdLst, ref __classCdLst, value);
            }
        }

        private ObservableCollection<Option> _ticketTypeLst;
        public ObservableCollection<Option> TicketTypeLst {
            get { return this._ticketTypeLst; }
            set {
                Set(() => TicketTypeLst, ref _ticketTypeLst, value);
                RaisePropertyChanged("RouteTicketTypeLst");
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            GetFilterResult(true);
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            //LoadUpdateFerryHelicopterTicketsCostData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetUpdateFerryHelicopterTicketsCostResult(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(UpdateFerryHelicopterTicketsCostDtlView), "", _param, true, ActionType.INSERT);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            Run_Base_Command(CommandLst.SearchCommand);
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region Grid Command
        private ICommand __editRecordCmd;
        public ICommand EditRecordCmd {
            get {
                if (__editRecordCmd == null) {
                    __editRecordCmd = new RelayCommand<object>((param) => EditRecord(param));
                }
                return __editRecordCmd;
            }
        }

        private void EditRecord(object pRecord) {
            GetUpdateFerryHelicopterTicketsCostResult result = pRecord as GetUpdateFerryHelicopterTicketsCostResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = FunctionCd };
            CreatePopup(typeof(UpdateFerryHelicopterTicketsCostDtlView), "", _param, true, ActionType.UPDATE);
            GetFilterResult(false);
            LoadData();
        }

        private ICommand __terminateRecordCmd;
        public ICommand TerminateRecordCmd {
            get {
                if (__terminateRecordCmd == null)
                    __terminateRecordCmd = new RelayCommand<object>((param) => TerminateRecord(param));
                return __terminateRecordCmd;
            }
        }

        private void TerminateRecord(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                IsBusy = true;
                try {
                    GetUpdateFerryHelicopterTicketsCostResult result = pRecord as GetUpdateFerryHelicopterTicketsCostResult;


                    List<SetUpdateFerryHelicopterTicketsCostResult> list = new List<SetUpdateFerryHelicopterTicketsCostResult>();
                    list.Add(
                            new SetUpdateFerryHelicopterTicketsCostResult {
                                RowID = result.RowID,
                                wRouteID = result.wRouteID,
                                wVehicleType = "FERRY",
                                wStartDate = result.wStartDate,
                                wEndDate = result.wEndDate,
                                wTicketType = result.wTicType,
                                wClassCd = result.wFerryClass,
                                wSellingAmt = 0,
                                wTax = result.wTax,
                                wRate = result.wRate,
                                wStatus = result.wStatus,
                                //wUpdBy = (long)LoginInfo.wUserRid,
                                wUpdBy = base.UpdateUserRid ?? 0,
                                wUpdDt = DateTime.Now
                            });

                    SetUpdateFerryHelicopterTicketsCostRt rt = new SetUpdateFerryHelicopterTicketsCostRt();
                    rt.pLst = list.ToArray();
                    rt.bActionType = 'D';
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
                    rt.bIp = LoginInfo.wCurrentIp;
                    SetUpdateFerryHelicopterTicketsCostRp _rp = __repository.SetUpdateFerryHelicopterTicketsCost(rt, ActionType.DELETE);
                    if (!_rp.msg.Equals("OK")) {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Update Ticket Cost Details", ActionType.DELETE.ToString(), _rp.msg));
                    } else {
                        Run_CloseCommand();
                    }


                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Update Ticket Cost Terminate", ex.Message));
                } finally {
                    IsBusy = false;
                }
            }
            GetFilterResult(false);
            LoadData();
        }

        #endregion

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult> __UpdateFerryHelicopterTicketsCostData;
        public ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult> UpdateFerryHelicopterTicketsCostData {
            get { return __UpdateFerryHelicopterTicketsCostData; }
            set { Set(() => UpdateFerryHelicopterTicketsCostData, ref __UpdateFerryHelicopterTicketsCostData, value); }
        }
        #endregion

        #region Private Function
        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                UpdateFerryHelicopterTicketsCostData = new ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult>(list);
                GetRoute();
                _UcPagerVM.RecordCount = UpdateFerryHelicopterTicketsCostData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                if (UpdateFerryHelicopterTicketsCostData != null)
                    UpdateFerryHelicopterTicketsCostData.Clear();

                _UcPagerVM.RecordCount = 0;
            }

            this.IsBusy = false;
        }

        private async Task<GetUpdateFerryHelicopterTicketsCostResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetUpdateFerryHelicopterTicketsCostRt() {
                pTicketType = __ticketTypeKey,
                pStartDate = __startDateKey,
                pEndDate = __endDateKey,
                pRoute = __routeKey,
                pClassCd = __classCdKey,
                pStatus = __statusKey,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize,
                bIp = LoginInfo.wCurrentIp
            };

            try {
                var response = await __repository.GetUpdateFerryHelicopterTicketsCostAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtTickettype_DESC|") == 0) {//wSvCtrCode
                                list = list.OrderByDescending(s => s.wTicType).ToArray();
                            } else if (_sort.IndexOf("|txtTickettype|") == 0) {
                                list = list.OrderBy(s => s.wTicType).ToArray();
                            } else if (_sort.IndexOf("|txtStartdate_DESC|") == 0) {//wIssueLocation
                                list = list.OrderByDescending(s => s.wStartDate).ToArray();
                            } else if (_sort.IndexOf("|txtStartdate|") == 0) {
                                list = list.OrderBy(s => s.wStartDate).ToArray();
                            } else if (_sort.IndexOf("|txtEnddate_DESC|") == 0) { //wTicketNo
                                list = list.OrderByDescending(s => s.wEndDate).ToArray();
                            } else if (_sort.IndexOf("|txtEnddate|") == 0) {
                                list = list.OrderBy(s => s.wEndDate).ToArray();
                            } else if (_sort.IndexOf("|txtRate_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wRate).ToArray();
                            } else if (_sort.IndexOf("|wValidDate|") == 0) {
                                list = list.OrderBy(s => s.wRate).ToArray();
                            } else if (_sort.IndexOf("|txtTax_DESC|") == 0) { //wTicketType
                                list = list.OrderByDescending(s => s.wTax).ToArray();
                            } else if (_sort.IndexOf("|wTicketType|") == 0) {
                                list = list.OrderBy(s => s.wTax).ToArray();
                            } else if (_sort.IndexOf("|txtTravelClass_DESC|") == 0) { //wFerryClass
                                list = list.OrderByDescending(s => s.wFerryClass).ToArray();
                            } else if (_sort.IndexOf("|txtTravelClass|") == 0) {
                                list = list.OrderBy(s => s.wFerryClass).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                list = list.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                list = list.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                list = list.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }

                        return list;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + response.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }

            return null;
        }

        private void LoadTicketType() {
            try {
                TicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void LoadClassCd() {
            try {
                ClassCdLst = new DataList<Option>(Helper.Utils.GetLookupList(CRMConstant.FerryClass));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadStatus() {
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __classCdKey = null;
            __endDateKey = null;
            __routeKey = null;
            __startDateKey = null;
            __statusKey = null;
            __ticketTypeKey = null;

            if (!pIsInit) {
                __classCdKey = __spvm.UcList2VM.Key;
                __routeKey = __spvm.wText1;
                __statusKey = char.Parse(__spvm.UcList3VM.Key);
                __ticketTypeKey = __spvm.UcList1VM.Key;

                if (__spvm.UcDateVM.wDate != null)
                    __startDateKey = __spvm.UcDateVM.wDate.Value.Date;

                if (__spvm.UcDate2VM.wDate != null)
                    __endDateKey = __spvm.UcDate2VM.wDate.Value.Date;
            }
        }

        private void GetRoute() {
            try {
                string _routeFromName = "";
                string _routeToName = "";
                string _symbol = "";

                if (UpdateFerryHelicopterTicketsCostData != null && UpdateFerryHelicopterTicketsCostData.Count > 0 && SysInfo.mCRMDBLookup != null && SysInfo.mCRMDBLookup.Count > 0) {
                    foreach (GetUpdateFerryHelicopterTicketsCostResult _item in UpdateFerryHelicopterTicketsCostData) {
                        _routeFromName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_ROUTE_LOCATION" && obj.wCode == _item.wRouteFrom).Select(obj => obj.wTitle).FirstOrDefault();
                        _routeToName = SysInfo.mCRMDBLookup.Where(obj => obj.wType == "FERRY_ROUTE_LOCATION" && obj.wCode == _item.wRouteTo).Select(obj => obj.wTitle).FirstOrDefault();

                        if (_item.wIsTwoWay == 'Y')
                            _symbol = "<->";
                        else if (_item.wIsTwoWay == 'N')
                            _symbol = "->";

                        _item.wRoute = _item.wRouteFrom + ' ' + _routeFromName + _symbol + _item.wRouteTo + ' ' + _routeToName;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }
        #endregion

        #region UC
        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadTicketType();
                    LoadClassCd();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = TicketTypeLst.ToList(),
                            pUcList_ItemListName = Lang.txtFerryTicketType,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Date,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.wStartDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Date2,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pDate_DateText = Lang.wEndDate,
                            pDateIsShowDate = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 4,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wRoute,
                            pIsEnable = true
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 5,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = ClassCdLst.ToList(),
                            pUcList_ItemListName = Lang.wFerryClass,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList3,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 6,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = StatusLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });
                }

                return __spvm;
            }
        }
        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

                    break;
            }
        }

        #endregion

    }
}
