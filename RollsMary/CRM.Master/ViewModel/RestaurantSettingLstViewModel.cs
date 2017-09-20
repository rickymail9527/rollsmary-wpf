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
    class RestaurantSettingLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (__spvm != null)
                __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RestaurantSettingLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private string __statusKey1 = " ";
        private UcPagerViewModel __UcPagerVM;
        #endregion private properties

        public RestaurantSettingLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.RESTAURANTSETTING;
            ModuleTitle = "RESTAURANTSETTING";
            TitleName = Lang.typeRESTAURANT_Core;
            base.Set_ViewModel();

        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.AddCommand, true);
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            LoadData();

            base.Preload();
        }

        #region ICommand           
        private ICommand __editRestaurantSetting;
        public ICommand EditRestaurantSetting {
            get {
                if (__editRestaurantSetting == null) {
                    __editRestaurantSetting = new RelayCommand<object>((param) => EditRestaurantSettingInfo(param));
                }
                return __editRestaurantSetting;
            }
        }

        private ICommand __removeRestaurantSetting;
        public ICommand RemoveRestaurantSetting {
            get {
                if (__removeRestaurantSetting == null)
                    __removeRestaurantSetting = new RelayCommand<object>((param) => DeleteRestaurantSetting(param));

                return __removeRestaurantSetting;
            }
        }

        #endregion

        #region Data Binding
        private ObservableCollection<GetRestaurantSettings_MasterResult> __GetRestaurantSettingsResult;
        public ObservableCollection<GetRestaurantSettings_MasterResult> GetRestaurantSettingsResult {
            get { return __GetRestaurantSettingsResult; }
            set { Set(() => GetRestaurantSettingsResult, ref __GetRestaurantSettingsResult, value); }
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
            //SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            __statusKey1 = __spvm.UcList1VM.Key;
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = GetRestaurantSettingsResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.RESTAURANTSETTINGDTL };
            CreatePopup(typeof(RestaurantSettingDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();
        }
        #endregion

        #region UcPagerVM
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

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }
        #endregion

        #region UC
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

        #region Function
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

        #region private method
        private void DeleteRestaurantSetting(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetRestaurantSettings_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetRestaurantSettings_MasterResult _result = pRecord;

                SetRestaurantSettingResult _restaurantSettingResult = new SetRestaurantSettingResult();
                _restaurantSettingResult.RowID = _result.RowID;
                _restaurantSettingResult.wIsBtm = _result.wIsBtm;
                _restaurantSettingResult.wIsSign = _result.wIsSign;

                List<SetRestaurantSettingResult> list = new List<SetRestaurantSettingResult>();
                list.Add(_restaurantSettingResult);

                SetRestaurantSettingRt rt = new SetRestaurantSettingRt();
                rt.pLst = list.ToArray();
                rt.bActionType = ActionType.DELETE.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                ParamIn.bActionType = ActionType.DELETE;
                SetRestaurantSettingRp _rp = __repository.SetRestaurantSetting(rt, ParamIn.bActionType);

                LoadData();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", Lang.typeRESTAURANT_Core, ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetRestaurantSettings_MasterResult);
        }
        #endregion

        private void EditRestaurantSettingInfo(object pRecord) {
            GetRestaurantSettings_MasterResult result = pRecord as GetRestaurantSettings_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.RESTAURANTSETTING };
            CreatePopup(typeof(RestaurantSettingDtlView), "", _param, true, ActionType.UPDATE);
            LoadData();

        }

        private async void LoadData() {
            IsBusy = true;
            try {
                GetRestaurantSettingsRt _rt = new GetRestaurantSettingsRt() {
                    pStatus = string.IsNullOrEmpty(__statusKey1) ? "" : __statusKey1,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize
                };
                GetRestaurantSettingsRp _u = await __repository.GetRestaurantSettingAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetRestaurantSettings_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";

                        GetRestaurantSettingsResult = new ObservableCollection<GetRestaurantSettings_MasterResult>(_lst);
                        __UcPagerVM.RecordCount = GetRestaurantSettingsResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        if (GetRestaurantSettingsResult != null)
                            GetRestaurantSettingsResult.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally { IsBusy = false; }
        }
        #endregion


    }
}
