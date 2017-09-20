using CRM.Booking.BookingService;
using CRM.Booking.Service;
using CRM.Booking.View;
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
        private IBookingRepository __repository;
        //private bool _isFerry = false;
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

        private bool __isFerry = false;
        public bool IsFerry {
            get { return this.__isFerry; }
            set {
                Set(() => IsFerry, ref __isFerry, value);
                RaisePropertyChanged("IsFerry");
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
            if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.UPDATEHELITICKETCOSTS) {
                SetDataForHeli();
                LoadUpdateFerryHelicopterTicketsCostData();
            } else if (ParamIn != null && ParamIn.bFunctionCd == ViewModelCode.UPDATETICKETCOSTS) {
                SetDataForFerry();
                LoadUpdateFerryHelicopterTicketsCostData();
            }

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);

            base.Preload();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadUpdateFerryHelicopterTicketsCostData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetUpdateFerryHelicopterTicketsCostResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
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
            __key1 = "";
            __key2 = "";
            LoadUpdateFerryHelicopterTicketsCostData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {

            SearchStr = __spvm.GetSearchStr();
            if (IsFerry)
                __key1 = __spvm.UcList1VM.Key;
            else
                __key2 = __spvm.UcList1VM.Key;


            _UcPagerVM.PageNum = 1;
            //LoadUpdateFerryHelicopterTicketsCostData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = new GetUpdateFerryHelicopterTicketsCostResult(), bActionType = ActionType.INSERT, bFunctionCd = FunctionCd };
            CreatePopup(typeof(UpdateFerryHelicopterTicketsCostDtlView), "", _param, true, ActionType.INSERT);
            LoadUpdateFerryHelicopterTicketsCostData();
            base.Run_AddCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pFunctionCd != null && pFunctionCd == ViewModelCode.UPDATEHELITICKETCOSTSDTL) {
                SetDataForHeli();
            } else {
                SetDataForFerry();
            }

            LoadUpdateFerryHelicopterTicketsCostData();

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
            LoadUpdateFerryHelicopterTicketsCostData();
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
                    if (IsFerry) {
                        list.Add(
                                new SetUpdateFerryHelicopterTicketsCostResult {
                                    RowID = result.RowID,
                                    wRouteID = result.wRouteId,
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
                    } else {
                        list.Add(
                                new SetUpdateFerryHelicopterTicketsCostResult {
                                    RowID = result.RowID,
                                    wRouteID = result.wRouteId,
                                    wVehicleType = "HELI",
                                    wStartDate = result.wStartDate,
                                    wEndDate = result.wEndDate,
                                    wTicketType = string.Empty,
                                    wClassCd = string.Empty,
                                    wSellingAmt = 0,
                                    wTax = 0,
                                    wRate = 0,
                                    wStatus = result.wStatus,
                                    //wUpdBy = (long)LoginInfo.wUserRid,
                                    wUpdBy = base.UpdateUserRid ?? 0,
                                    wUpdDt = DateTime.Now
                                });
                    }

                    SetUpdateFerryHelicopterTicketsCostRt rt = new SetUpdateFerryHelicopterTicketsCostRt();
                    rt.pLst = list.ToArray();
                    rt.bActionType = 'D';
                    rt.bMainCompNo = LoginInfo.wCompMainNo;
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
            LoadUpdateFerryHelicopterTicketsCostData();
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

        #region LoadUpdateFerryHelicopterTicketsCostData
        private string __key1 = "";
        private string __key2 = "";

        private async void LoadUpdateFerryHelicopterTicketsCostData() {
            this.IsBusy = true;

            var list = await this.LoadUpdateFerryHelicopterTicketsCostData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                UpdateFerryHelicopterTicketsCostData = new ObservableCollection<GetUpdateFerryHelicopterTicketsCostResult>(list);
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

        private async Task<GetUpdateFerryHelicopterTicketsCostResult[]> LoadUpdateFerryHelicopterTicketsCostData(int pageNum, int pageSize) {
            var request = new GetUpdateFerryHelicopterTicketsCostRt() {
                pVehicleType = IsFerry == true ? "FERRY" : "HELI",
                pTicType = (__key1 == null) || string.IsNullOrEmpty(__key1) || __key1 == "" ? "" : __key1,
                pStatus = (__key2 == null) || string.IsNullOrEmpty(__key2) || __key2 == "" ? "" : __key2,
                bLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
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
                            } else if (_sort.IndexOf("|wRoute_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|wRoute|") == 0) {
                                list = list.OrderBy(s => s.wRoute).ToArray();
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
        #endregion

        private void LoadFilterDropDown() {
            IsBusy = true;
            try {
                if (IsFerry) {
                    TicketTypeLst = Helper.Utils.GetLookupList("FERRY_TICKET_TYPE");
                } else {
                    StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void SetDataForFerry() {
            FunctionCd = ViewModelCode.UPDATETICKETCOSTS;
            ModuleTitle = "UPDATETICKETCOSTS";
            TitleName = Lang.typeUPDATEFERRYHELICOPTERTICKETSCOSTLST_Core;
            IsFerry = true;
            LoadFilterDropDown();
            SearchPanelVM.SearchPanelModel[0].pUcList_ItemList = TicketTypeLst.ToList();
            SearchPanelVM.SearchPanelModel[0].pUcList_ItemListName = Lang.pwTicType;
        }

        private void SetDataForHeli() {
            FunctionCd = ViewModelCode.UPDATEHELITICKETCOSTS;
            ModuleTitle = "UPDATEHELITICKETCOSTS";
            TitleName = Lang.typeUPDATEHELITICKETCOSTS_Core;
            IsFerry = false;
            LoadFilterDropDown();
            SearchPanelVM.SearchPanelModel[0].pUcList_ItemList = StatusLst.ToList();
            SearchPanelVM.SearchPanelModel[0].pUcList_ItemListName = Lang.wStatus;
        }

        #region UC

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();
                    LoadFilterDropDown();
                    if (IsFerry) {
                        __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pUcList_ItemListName = Lang.pwTicType,
                          pVisibility = true,
                          pSeq = 1,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemList = TicketTypeLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });
                    } else {
                        __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = StatusLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });
                    }
                }

                return __spvm;
            }
            set {
                Set(() => SearchPanelVM, ref __spvm, value);
            }

        }

        #endregion

        #region UcPagerVM
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadUpdateFerryHelicopterTicketsCostData();
                    break;
            }
        }

        #endregion

    }
}
