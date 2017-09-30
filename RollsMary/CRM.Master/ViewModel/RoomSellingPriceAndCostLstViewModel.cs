using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class RoomSellingPriceAndCostLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomSellingPriceAndCostLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        #endregion private properties

        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public RoomSellingPriceAndCostLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTLST;
            ModuleTitle = "ROOMSELLINGPRICEANDCOSTLST";
            TitleName = Lang.typeROOMSELLINGPRICEANDCOSTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadHotelRoomPriceData();
            LoadStatus();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadHotelRoomPriceData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            __UcPagerVM.PageNum = 1;
            //LoadHotelRoomPriceData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            ModelBase _param = new ModelBase() { bData = HotelRoomPriceResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL };
            CreatePopup(typeof(RoomSellingPriceAndCostDtlView), "", _param, true, ActionType.INSERT);
            LoadHotelRoomPriceData();

            base.Run_AddCommand();
        }

        #endregion

        #region Command

        #region EditHotelCommand
        private ICommand __editHotelRoomPrice;
        public ICommand editHotelRoomPrice {
            get {
                if (__editHotelRoomPrice == null) {
                    __editHotelRoomPrice = new RelayCommand<object>((param) => EditHotelRoomPrice(param));
                }
                return __editHotelRoomPrice;
            }
        }
        private void EditHotelRoomPrice(object pRecord) {
            GetHotelRoomPricingResult _result = pRecord as GetHotelRoomPricingResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMSELLINGPRICEANDCOSTDTL };
            CreatePopup(typeof(RoomSellingPriceAndCostDtlView), "", _param, true, ActionType.UPDATE);
            LoadHotelRoomPriceData();
        }
        #endregion

        #region RemoveHotelRoomPriceCommand
        private ICommand __removeHotelRoomPrice;
        public ICommand removeHotelRoomPrice {
            get {
                if (__removeHotelRoomPrice == null)
                    __removeHotelRoomPrice = new RelayCommand<object>((param) => RemoveHotelRoomPrice(param));
                return __removeHotelRoomPrice;
            }
        }

        private void RemoveHotelRoomPrice(object pRecord) {

            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetHotelRoomPricingResult pRecord) {
            IsBusy = true;
            try {
                GetHotelRoomPricingResult result = pRecord;
                List<SetHotelRoomPricingResult> list = new List<SetHotelRoomPricingResult>();
                list.Add(
                    new SetHotelRoomPricingResult {
                        RowID = result.RowID,
                        wHotelRoomRid = result.wHotelRoomRid,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wIsSpecialDate = result.wIsSpecialPeriod,
                        wStatus = result.wStatus
                    });
                SetHotelRoomPricingRt rt = new SetHotelRoomPricingRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetHotelRoomPricing(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "HotelRoomPrice Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadHotelRoomPriceData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetHotelRoomPricingResult);
        }
        #endregion

        #endregion

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetHotelRoomPricingResult> __HotelRoomPriceResultData;
        public ObservableCollection<GetHotelRoomPricingResult> HotelRoomPriceResultData {
            get { return __HotelRoomPriceResultData; }
            set { Set(() => HotelRoomPriceResultData, ref __HotelRoomPriceResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }
        #endregion

        #region Function
        private async void LoadHotelRoomPriceData() {
            IsBusy = true;
            try {
                GetHotelRoomPricingRt _rt = new GetHotelRoomPricingRt() {
                    pHotelRid = string.IsNullOrWhiteSpace(__spvm.UcList1VM.Key) ? 0 : long.Parse(__spvm.UcList1VM.Key),
                    pStatus = string.IsNullOrWhiteSpace(__spvm.UcList2VM.Key) ? ' ' : __spvm.UcList2VM.Key.ToCharArray()[0],
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang

                };
                GetHotelRoomPricingRp _u = await __repository.GetHotelRoomPricingAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetHotelRoomPricingResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wRegion_DESC|") == 0) { //wRegion
                                                                               // _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wRegion|") == 0) {
                                // _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wHasAllotment_DESC|") == 0) { //wHasAllotment
                                                                                     //   _lst = _lst.OrderByDescending(s => s.wHasAllotment).ToArray();
                            } else if (_sort.IndexOf("|wHasAllotment|") == 0) {
                                //   _lst = _lst.OrderBy(s => s.wHasAllotment).ToArray();
                            } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                                                            //    _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                //   _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) {//wCurrency
                                _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrency|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                                                               //  _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                // _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCreateDate
                                _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCrtDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                            }
                        }
                        HotelRoomPriceResultData = new ObservableCollection<GetHotelRoomPricingResult>(_lst);
                        __UcPagerVM.RecordCount = HotelRoomPriceResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (HotelRoomPriceResultData != null)
                            HotelRoomPriceResultData.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }

            } catch (Exception ex) {

                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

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

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();
                _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelRp _u = __repository.GetHotel(new GetHotelRt { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = int.MaxValue });

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    _u.wLst = _u.wLst.OrderBy(s => s.wHotelCode).ToArray();
                    foreach (GetHotel_MasterResult _result in _u.wLst) {
                        _hotelLst.Add(new Option { Title = _result.wHotelCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                HotelLst = _hotelLst;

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

                    LoadHotel();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pVisibility = true,
                            pSeq = 1,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelLst.ToList(),
                            pUcList_ItemListName = Lang.txtHotelName,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList2,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 2,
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
                    LoadHotelRoomPriceData();
                    break;
            }
        }


        #endregion
    }
}






