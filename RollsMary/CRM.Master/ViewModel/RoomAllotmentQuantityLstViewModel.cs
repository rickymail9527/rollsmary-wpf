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
    public class RoomAllotmentQuantityLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentQuantityLstViewModel>(TypeKey);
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
                    // __UcPagerVM.PageSize = 999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public RoomAllotmentQuantityLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ROOMALLOTMENTQTYLST;
            ModuleTitle = "ROOMALLOTMENTQTYLST";
            TitleName = Lang.typeROOMALLOTMENTQUANTITYLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadRoomAllotmentQuantityData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadRoomAllotmentQuantityData();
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
            //LoadRoomAllotmentQuantityData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        #endregion

        #region AddCommand
        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = RoomAllotmentQuantityResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), "", _param, true, ActionType.UPDATE);
            LoadRoomAllotmentQuantityData();
            base.Run_AddCommand();
        }
        #endregion

        #region ExportCommand
        public override void Run_ListViewExportCommand(object pListView) {
            base.Base_ListViewExport<GetAllotmentHotelResult>(pListView);
        }
        #endregion

        #region Edit and Remove Command

        #region EditRoomAllotmentQuantityCommand
        private ICommand __editRoomAllotmentQuantity;
        public ICommand editRoomAllotmentQuantity {
            get {
                if (__editRoomAllotmentQuantity == null) {
                    __editRoomAllotmentQuantity = new RelayCommand<object>((param) => EditRoomAllotmentQuantity(param));
                }
                return __editRoomAllotmentQuantity;
            }
        }
        private void EditRoomAllotmentQuantity(object pRecord) {
            GetAllotmentHotelResult _result = pRecord as GetAllotmentHotelResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.ROOMALLOTMENTQTYDTL };
            CreatePopup(typeof(RoomAllotmentQuantityDtlView), "", _param, true, ActionType.UPDATE);
            LoadRoomAllotmentQuantityData();
        }
        #endregion

        #region RemoveRoomAllotmentQuantityCommand
        private ICommand __removeRoomAllotmentQuantity;
        public ICommand removeRoomAllotmentQuantity {
            get {
                if (__removeRoomAllotmentQuantity == null)
                    __removeRoomAllotmentQuantity = new RelayCommand<object>((param) => RemoveRoomAllotmentQuantity(param));
                return __removeRoomAllotmentQuantity;
            }
        }

        private void RemoveRoomAllotmentQuantity(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion


        private void OnDeleteData(GetAllotmentHotelResult pRecord) {
            IsBusy = true;

            try {
                GetAllotmentHotelResult result = pRecord;

                ActionAllotHotelResult actionResult = new ActionAllotHotelResult();
                actionResult.pAllotmentHotelResult = new SetAllotmentHotelResult {
                    RowID = result.RowID,
                    wHotelRid = result.wHotelRid,
                    wRoomRid = result.wRoomRid,
                    wIsSpecialDate = result.wIsSpecialDate,
                    wStartDate = result.wStartDate,
                    wEndDate = result.wEndDate,
                    wSeqNo = result.wSeqNo,
                    wStatus = 'A',
                    wCrtDt = DateTime.Now,
                    wCrtBy = base.UpdateUserRid ?? 0,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now
                };

                actionResult.pAllotmentHotelDtlResults = (new List<SetAllotmentHotelDtlResult>()).ToArray();

                ParamIn.bActionType = ActionType.DELETE;

                ActionAllotmentHotelRt _rt = new ActionAllotmentHotelRt();
                _rt.pResult = actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionAllotHotelRp _rp = __repository.ActionAllotmentHotel(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment Details", ParamIn.bActionType.ToString(), _rp.msg));
                }


            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "RoomAllotment Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadRoomAllotmentQuantityData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAllotmentHotelResult);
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
        private ObservableCollection<GetAllotmentHotelResult> __RoomAllotmentQuantityResultData;
        public ObservableCollection<GetAllotmentHotelResult> RoomAllotmentQuantityResultData {
            get { return __RoomAllotmentQuantityResultData; }
            set {
                Set(() => RoomAllotmentQuantityResultData, ref __RoomAllotmentQuantityResultData, value);
                RaisePropertyChanged("RoomAllotmentQuantityResultData");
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

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set { Set(() => HotelLst, ref __hotelLst, value); }
        }
        #endregion

        #region Function
        private async void LoadRoomAllotmentQuantityData() {
            IsBusy = true;
            try {
                GetAllotmentHotelRt _rt = new GetAllotmentHotelRt() {
                    pHotelRid = string.IsNullOrWhiteSpace(__spvm.UcList1VM.Key) ? 0 : long.Parse(__spvm.UcList1VM.Key),
                    pStatus = string.IsNullOrWhiteSpace(__spvm.UcList2VM.Key) ? ' ' : __spvm.UcList2VM.Key.ToCharArray()[0],
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    pwLangCd = LoginInfo.wUsrSysLang

                };
                GetAllotmentHotelRp _u = await __repository.GetAllotmentHotelAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAllotmentHotelResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|txtHotelName_DESC|") == 0) {//wHotelName
                                _lst = _lst.OrderByDescending(s => s.wHotelName).ToArray();
                            } else if (_sort.IndexOf("|txtHotelName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHotelName).ToArray();
                            } else if (_sort.IndexOf("|txtRoom_DESC|") == 0) {//wRoomName
                                _lst = _lst.OrderByDescending(s => s.wRoomName).ToArray();
                            } else if (_sort.IndexOf("|txtRoom|") == 0) {//
                                _lst = _lst.OrderBy(s => s.wRoomName).ToArray();
                            } else if (_sort.IndexOf("|wStartDate_DESC|") == 0) { //wStartDate
                                _lst = _lst.OrderByDescending(s => s.wStartDate).ToArray();
                            } else if (_sort.IndexOf("|wStartDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStartDate).ToArray();
                            } else if (_sort.IndexOf("|wEndDate_DESC|") == 0) { //wEndDate
                                _lst = _lst.OrderByDescending(s => s.wEndDate).ToArray();
                            } else if (_sort.IndexOf("|wEndDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wEndDate).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate_DESC|") == 0) { //wCrtDt
                                _lst = _lst.OrderByDescending(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wCreateDate|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdBy_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdBy).ToArray();
                            } else if (_sort.IndexOf("|wUpdBy|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdBy).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt_DESC|") == 0) { //wUpdDt
                                _lst = _lst.OrderByDescending(s => s.wUpdDt).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            }

                        }

                        RoomAllotmentQuantityResultData = new ObservableCollection<GetAllotmentHotelResult>(_lst);
                        __UcPagerVM.RecordCount = RoomAllotmentQuantityResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (RoomAllotmentQuantityResultData != null)
                            RoomAllotmentQuantityResultData.Clear();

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

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();
                _hotelLst.Add(new Option { Title = string.Empty, Key = "0" });
                GetHotelRp _u = __repository.GetHotel(new GetHotelRt { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = int.MaxValue });

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    _u.wLst = _u.wLst.OrderBy(s => s.wCode).ToArray();
                    foreach (GetHotel_MasterResult _result in _u.wLst) {
                        _hotelLst.Add(new Option { Title = _result.wCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                HotelLst = _hotelLst;

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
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
                    LoadRoomAllotmentQuantityData();
                    break;
            }
        }

        #endregion
    }
}






