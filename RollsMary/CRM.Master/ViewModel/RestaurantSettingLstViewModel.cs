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
        private List<MultipleSelection<long>> __hotelRidXMLKeys;
        private string __nameKey;
        private string __regionKey;
        private string __statusKey;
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

            GetFilterResult(true);
            //LoadData();
            Run_Base_Command(CommandLst.SearchCommand);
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

        private DataList<Option> __regionLst;
        public DataList<Option> RegionLst {
            get { return __regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
            }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
            }
        }
        #endregion

        #region Command
        public override void Run_ResetCommand() {
            __spvm?.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = GetRestaurantSettingsResult, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.RESTAURANTSETTINGDTL };
            CreatePopup(typeof(RestaurantSettingDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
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
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }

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

                    LoadRegion();
                    LoadHotel();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = RegionLst.ToList(),
                            pUcList_ItemListName = Lang.wRegion,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelLst.ToList(),
                            pUcList_ItemListName = Lang.wHotel,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList3,
                            pUcList_ItemListName = Lang.wStatus,
                            pVisibility = true,
                            pSeq = 4,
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

        private void LoadRegion() {
            try {
                RegionLst = new DataList<Option>(Helper.Utils.GetLookupList("REGION"));
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();

                var _rt = new GetHotelRt {
                    pStatus = 'A',
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };

                GetHotelRp _u = __repository.GetHotel(_rt);

                if (_u.msg.Equals("OK") && _u.wLst.Count() > 0) {
                    foreach (GetHotel_MasterResult _result in _u.wLst) {
                        _hotelLst.Add(new Option { Title = _result.wHotelCode + " - " + _result.wName, Key = _result.RowID.ToString() });
                    }
                }

                HotelLst = _hotelLst;

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + _ex.Message);
            }
        }

        private void GetFilterResult(bool pIsInit) {
            __hotelRidXMLKeys = new List<MultipleSelection<long>>();
            __nameKey = null;
            __regionKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __nameKey = __spvm.wText1;
                __regionKey = __spvm.UcList1VM.Key;
                __statusKey = __spvm.UcList3VM.Key;

                __spvm.UcList2VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __hotelRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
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
                rt.bIp = LoginInfo.wCurrentIp;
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
                    pRegion = __regionKey,
                    pName = __nameKey,
                    pHotelRidXML = __hotelRidXMLKeys.ToArray(),
                    pStatus = __statusKey,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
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
