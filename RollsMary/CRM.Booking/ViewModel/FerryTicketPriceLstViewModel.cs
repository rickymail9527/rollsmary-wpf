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
    /// <summary>
    /// CRM > 票務管理 > 船票紀錄
    /// </summary>
    public class FerryTicketPriceLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FerryTicketPriceLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IBookingRepository __repository;
        #endregion private properties

        public const string FERRYTICKETPRICE = "FERRYTICKETPRICE";

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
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

        public FerryTicketPriceLstViewModel(IBookingRepository pRepository) {
            __repository = pRepository;

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting           
            FunctionCd = ViewModelCode.TICKETPRICINGLST;
            ModuleTitle = "TICKETPRICINGLST";
            TitleName = Lang.typeTICKETPRICINGLST_Core;
            wHeaderTitle = TitleName;
            base.Set_ViewModel();

        }

        public override void Preload() {

            if (ParamIn != null && ParamIn.bFunctionCd == FERRYTICKETPRICE) {
                VehicleType = "FERRY"; // Ferry code
                IsFerry = true;
            } else {
                SetDataForHeli();
            }

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            LoadData();
            base.Preload();
        }

        public async override void Run_ListViewExportAllCommand(object pListView) {
            this.IsBusy = true;

            var list = await this.LoadData(1, int.MaxValue);
            if (list?.Any() == true) {
                ExportToExcel.ExportFromListView<GetTicketPricingResult>(pListView as ListView, list);
            }

            base.Run_ListViewExportAllCommand(pListView);

            this.IsBusy = false;
        }

        #region Command
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __statusKey1 = " ";
            LoadData();
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            // SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __statusKey1 = __spvm.UcList1VM.Key;
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            //__spvm.UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            string bFunctionCdType = ViewModelCode.TICKETPRICINGDTL;

            if (ParamIn.bFunctionCd != FERRYTICKETPRICE) {
                bFunctionCdType = ViewModelCode.HELICOPTERTICKETPRICEDTL;
            }

            ModelBase _param = new ModelBase() { bData = new GetTicketPricingResult(), bActionType = ActionType.INSERT, bFunctionCd = bFunctionCdType };
            CreatePopup(typeof(FerryTicketPriceDtlView), "", _param, true, ActionType.INSERT);
            LoadData();
            base.Run_AddCommand();
        }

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
            GetTicketPricingResult _rec = pRecord as GetTicketPricingResult;
            string bFunctionCdType = ViewModelCode.TICKETPRICINGDTL;

            if (ParamIn.bFunctionCd != FERRYTICKETPRICE) {
                bFunctionCdType = ViewModelCode.HELICOPTERTICKETPRICEDTL;
            }

            ModelBase _param = new ModelBase() { bData = _rec, bActionType = ActionType.UPDATE, bFunctionCd = bFunctionCdType, bRowID = (pRecord as GetTicketPricingResult).RowID };
            //CreatePage(typeof(FerryTicketPriceDtlView).Module.Name, typeof(FerryTicketPriceDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(FerryTicketPriceDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();

        }

        private ICommand __removeTicketAllotment;
        public ICommand removeTicketAllotment {
            get {
                if (__removeTicketAllotment == null)
                    __removeTicketAllotment = new RelayCommand<object>((param) => RemoveTicketAllotment(param));
                return __removeTicketAllotment;
            }
        }

        private void RemoveTicketAllotment(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord }, "TICKETPRICINGLST");
            }
        }

        private void OnDeleteData(GetTicketPricingResult pRecord) {
            IsBusy = true;
            try {
                GetTicketPricingResult _rec = pRecord;
                List<SetTicketPricingResult> list = new List<SetTicketPricingResult>();
                list.Add(
                    new SetTicketPricingResult {
                        RowID = _rec.RowID,
                        wStatus = _rec.wStatus,
                        wIsSpecialPeriod = _rec.wIsSpecialPeriod
                    });
                SetTicketPricingRt rt = new SetTicketPricingRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetTicketPricing(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Ticket Price Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetTicketPricingResult);
        }
        #endregion
        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetTicketPricingResult> __lvData;
        public ObservableCollection<GetTicketPricingResult> lvData {
            get { return __lvData; }
            set { Set(() => lvData, ref __lvData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private string __VehicleType;
        public string VehicleType {
            get { return this.__VehicleType; }
            set {
                Set(() => VehicleType, ref __VehicleType, value);
                RaisePropertyChanged("VehicleType");
            }
        }

        private string __wHeaderTitle;
        public string wHeaderTitle { get { return __wHeaderTitle; } set { Set(() => wHeaderTitle, ref __wHeaderTitle, value); } }
        #endregion

        #region Function
        private string __statusKey1 = " ";

        private async void LoadData() {
            this.IsBusy = true;

            var list = await this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize);
            if (list?.Any() == true) {
                lvData = new ObservableCollection<GetTicketPricingResult>(list);
                __UcPagerVM.RecordCount = lvData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                if (__spvm != null) {
                    __spvm.ShowShortSearchPanel();
                }
            } else {
                __UcPagerVM.RecordCount = 0;
                if (lvData != null)
                    lvData.Clear();

                __UcPagerVM.RecordCount = 0;
                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
            }

            this.IsBusy = false;
        }

        private async Task<GetTicketPricingResult[]> LoadData(int pageNum, int pageSize) {
            var request = new GetTicketPricingRt() {
                wStatus = Convert.ToChar(string.IsNullOrEmpty(__statusKey1) ? "" : __statusKey1),
                wVehicleType = VehicleType,
                pwLangCd = LoginInfo.wUsrSysLang,
                bPageNum = pageNum,
                bPageSize = pageSize
            };

            try {
                var response = await __repository.GetTicketPricingAsync(request);
                if (response.msg == "OK") {
                    if (response.wRecordCount > 0) {
                        var list = response.wLst;

                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wFerryClass_DESC|") == 0) {//wSvCtrCode
                                list = list.OrderByDescending(s => s.wClassCd).ToArray();
                            } else if (_sort.IndexOf("|wFerryClass|") == 0) {
                                list = list.OrderBy(s => s.wClassCd).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) {//wIssueLocation
                                list = list.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                list = list.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wRoute_DESC|") == 0) { //wTicketNo
                                list = list.OrderByDescending(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|wRoute|") == 0) {
                                list = list.OrderBy(s => s.wRoute).ToArray();
                            } else if (_sort.IndexOf("|wCost_DESC|") == 0) {//wValidDate
                                list = list.OrderByDescending(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wCost|") == 0) {
                                list = list.OrderBy(s => s.wCost).ToArray();
                            } else if (_sort.IndexOf("|wPrice_DESC|") == 0) { //wTicketType
                                list = list.OrderByDescending(s => s.wAmount).ToArray();
                            } else if (_sort.IndexOf("|wPrice|") == 0) {
                                list = list.OrderBy(s => s.wAmount).ToArray();
                            } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) { //wRoute
                                list = list.OrderByDescending(s => s.wStartDate).ToArray();
                            } else if (_sort.IndexOf("|wStartDate|") == 0) {
                                list = list.OrderBy(s => s.wStartDate).ToArray();
                            } else if (_sort.IndexOf("|wEndDate_DESC|") == 0) { //wFerryClass
                                list = list.OrderByDescending(s => s.wEndDate).ToArray();
                            } else if (_sort.IndexOf("|wEndDate|") == 0) {
                                list = list.OrderBy(s => s.wEndDate).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wAmount
                                list = list.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                list = list.OrderBy(s => s.wStatus).ToArray();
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

        private void LoadStatus() {
            IsBusy = true;
            try {
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void SetDataForHeli() {
            VehicleType = "HELI"; // Helicopter code
            IsFerry = false;

            FunctionCd = ViewModelCode.HELICOPTERTICKETPRICELST;
            ModuleTitle = "HELICOPTERTICKETPRICELST";
            TitleName = Lang.typeHELICOPTERTICKETPRICELST_Core;
            wHeaderTitle = TitleName;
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

                    LoadStatus();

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
                    LoadData();
                    break;
            }
        }

        #endregion
    }
}
