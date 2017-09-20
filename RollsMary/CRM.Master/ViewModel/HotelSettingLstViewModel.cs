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
    public class HotelSettingLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<HotelSettingLstViewModel>(TypeKey);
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

        public HotelSettingLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.HOTELSETTINGLST;
            ModuleTitle = "HOTELSETTINGLST";
            TitleName = Lang.typeHOTELSETTINGLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadHotelSettingData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadHotelSettingData();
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
            //LoadHotelSettingData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = HotelResultData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.HOTELSETTINGDTL };
            CreatePopup(typeof(HotelSettingDtlView), "", _param, true, ActionType.INSERT);
            LoadHotelSettingData();

            base.Run_AddCommand();
        }

        #endregion

        #region Command

        #region EditHotelCommand
        private ICommand __editHotel;
        public ICommand editHotel {
            get {
                if (__editHotel == null) {
                    __editHotel = new RelayCommand<object>((param) => EditHotel(param));
                }
                return __editHotel;
            }
        }
        private void EditHotel(object pRecord) {
            GetHotel_MasterResult _result = pRecord as GetHotel_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.HOTELSETTINGDTL };
            CreatePopup(typeof(HotelSettingDtlView), "", _param, true, ActionType.UPDATE);
            LoadHotelSettingData();
        }
        #endregion

        #region RemoveHotelCommand
        private ICommand __removeHotel;
        public ICommand removeHotel {
            get {
                if (__removeHotel == null)
                    __removeHotel = new RelayCommand<object>((param) => RemoveHotel(param));
                return __removeHotel;
            }
        }

        private void RemoveHotel(object pRecord) {

            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetHotel_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetHotel_MasterResult result = pRecord;
                List<SetHotelResult> list = new List<SetHotelResult>();
                list.Add(
                    new SetHotelResult {
                        RowID = result.RowID,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wStatus = 'T',
                        wIsBase = '0',
                    });
                SetHotelRt rt = new SetHotelRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                __repository.SetHotel(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Hotel Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
            LoadHotelSettingData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetHotel_MasterResult);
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
        private ObservableCollection<GetHotel_MasterResult> __HotelResultData;
        public ObservableCollection<GetHotel_MasterResult> HotelResultData {
            get { return __HotelResultData; }
            set { Set(() => HotelResultData, ref __HotelResultData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        #endregion

        #region Function
        private async void LoadHotelSettingData() {
            IsBusy = true;
            try {
                GetHotelRt _rt = new GetHotelRt() {
                    pStatus = string.IsNullOrWhiteSpace(__spvm.UcList1VM.Key) ? ' ' : __spvm.UcList1VM.Key.ToCharArray()[0],
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize
                };
                GetHotelRp _u = await __repository.GetHotelAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetHotel_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wRegion_DESC|") == 0) { //wRegion
                                _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wRegion|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wHasAllotment_DESC|") == 0) { //wHasAllotment
                                _lst = _lst.OrderByDescending(s => s.wIsBase).ToArray();
                            } else if (_sort.IndexOf("|wHasAllotment|") == 0) {
                                _lst = _lst.OrderBy(s => s.wIsBase).ToArray();
                            } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wEname_DESC|") == 0) {//wEname
                                _lst = _lst.OrderByDescending(s => s.wEname).ToArray();
                            } else if (_sort.IndexOf("|wEname|") == 0) {
                                _lst = _lst.OrderBy(s => s.wEname).ToArray();
                            } else if (_sort.IndexOf("|wJname_DESC|") == 0) {//wJname
                                _lst = _lst.OrderByDescending(s => s.wJname).ToArray();
                            } else if (_sort.IndexOf("|wJname|") == 0) {
                                _lst = _lst.OrderBy(s => s.wJname).ToArray();
                            } else if (_sort.IndexOf("|wThname_DESC|") == 0) {//wThname
                                _lst = _lst.OrderByDescending(s => s.wThname).ToArray();
                            } else if (_sort.IndexOf("|wThname|") == 0) {
                                _lst = _lst.OrderBy(s => s.wThname).ToArray();
                            } else if (_sort.IndexOf("|wKname_DESC|") == 0) {//wKname
                                _lst = _lst.OrderByDescending(s => s.wKname).ToArray();
                            } else if (_sort.IndexOf("|wKname|") == 0) {
                                _lst = _lst.OrderBy(s => s.wKname).ToArray();
                            } else if (_sort.IndexOf("|wCurrency_DESC|") == 0) {//wCurrency
                                _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrency|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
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
                        HotelResultData = new ObservableCollection<GetHotel_MasterResult>(_lst);
                        __UcPagerVM.RecordCount = HotelResultData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (HotelResultData != null)
                            HotelResultData.Clear();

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
                    LoadHotelSettingData();
                    break;
            }
        }
      
        #endregion
    }
}






