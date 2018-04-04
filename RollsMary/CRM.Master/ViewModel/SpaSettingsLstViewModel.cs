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
    public class SpaSettingsLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<SpaSettingsLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        GetSpaDetailResult _result;
        private string __nameKey;
        private List<MultipleSelection<long>> __hotelRidXMLKeys;
        private char? __statusKey;
        #endregion private properties

        #region Constructor
        public SpaSettingsLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
            GetSpaDetailResult _result = new GetSpaDetailResult();
            SpaDetailData = new ObservableCollection<GetSpaDetailResult>();
        }
        #endregion

        #region Command

        #region SearchCommand
        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            //LoadSpaDatailData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }
        #endregion

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            GetFilterResult(true);
            LoadSpaDatailData();
            base.Run_ResetCommand();
        }
        #endregion


        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = SpaDetailData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SPADTL };
            CreatePopup(typeof(SpaSettingsDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #region EditSpaCommand
        private ICommand _editSpa;
        public ICommand editSpa {
            get {
                if (_editSpa == null) {
                    _editSpa = new RelayCommand<object>((param) => EditSpa(param));
                }
                return _editSpa;
            }
        }
        private void EditSpa(object pRecord) {
            _result = pRecord as GetSpaDetailResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SPADTL };
            CreatePopup(typeof(SpaSettingsDtlView), "", _param, true, ActionType.UPDATE);
            LoadSpaDatailData();
        }
        #endregion

        #region RemoveHotelCommand

        private ICommand __removeSpa;
        public ICommand removeSpa {
            get {
                if (__removeSpa == null)
                    __removeSpa = new RelayCommand<object>((param) => RemoveSpa(param));
                return __removeSpa;
            }
        }

        private void RemoveSpa(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetSpaDetailResult pRecord) {
            IsBusy = true;
            try {
                GetSpaDetailResult result = pRecord;
                List<GetSpaDetailResult> list = new List<GetSpaDetailResult>();
                list.Add(
                    new GetSpaDetailResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wCrtDt = result.wCrtDt,
                        wUpdDt = DateTime.Now,
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetSpaDetailRt rt = new SetSpaDetailRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                var _rp = __repository.SetSpaDetail(rt, ActionType.DELETE);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Spa Delete ", _rp.msg));
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Spa Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadSpaDatailData();
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetSpaDetailResult);
        }
        #endregion

        #endregion

        #region Data Binding
        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        private ObservableCollection<GetSpaDetailResult> __SpaDetailData;
        public ObservableCollection<GetSpaDetailResult> SpaDetailData {
            get { return __SpaDetailData; }
            set { Set(() => SpaDetailData, ref __SpaDetailData, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        private DataList<Option> __hotelLst;
        public DataList<Option> HotelLst {
            get { return __hotelLst; }
            set {
                Set(() => HotelLst, ref __hotelLst, value);
            }
        }
        #endregion

        #region Function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SPALST;
            ModuleTitle = "SPALST";
            TitleName = Lang.typeSPALST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);

            GetFilterResult(true);
            //LoadSpaDatailData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private async void LoadSpaDatailData() {
            IsBusy = true;
            try {
                GetSpaDetailRt _rt = new GetSpaDetailRt() {
                    pName = __nameKey,
                    pHotelRidXML = __hotelRidXMLKeys.ToArray(),
                    pwStatus = __statusKey,
                    pwLangcd = LoginInfo.wUsrSysLang,
                    bPageNum = UcPagerVM.PageNum,
                    bPageSize = UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetSpaDetailRp _u = await __repository.GetSpaDetailAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetSpaDetailResult[] _lst = _u.WLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdDt|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdDt).ToArray();
                            }
                        }
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                        SpaDetailData = new ObservableCollection<GetSpaDetailResult>(_lst);
                        UcPagerVM.RecordCount = SpaDetailData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                    } else {
                        UcPagerVM.RecordCount = 0;
                        if (SpaDetailData != null)
                            SpaDetailData.Clear();

                        UcPagerVM.RecordCount = 0;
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
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadHotel() {
            try {
                DataList<Option> _hotelLst = new DataList<Option>();

                GetHotelRp _u = __repository.GetHotel(new GetHotelRt { pStatus = 'A', bLangCd = LoginInfo.wUsrSysLang, bPageNum = 1, bPageSize = int.MaxValue, bIp = LoginInfo.wCurrentIp });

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
            __nameKey = null;
            __hotelRidXMLKeys = new List<MultipleSelection<long>>();
            __statusKey = null;

            if (!pIsInit) {
                __nameKey = __spvm.wText1;
                __statusKey = char.Parse(__spvm.UcList2VM.Key);

                __spvm.UcList1VM.ItemList.Where(obj => obj.IsSelected == true).ToList().ForEach(obj => { __hotelRidXMLKeys.Add(new MultipleSelection<long>() { SelectionItem = long.Parse(obj.Key) }); });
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
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wSpaName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = HotelLst.ToList(),
                            pUcList_ItemListName = Lang.wHotel,
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Multiple,
                            pUcList_ShowType = UcListShowType.ListBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wStatus,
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
        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    // _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadSpaDatailData();
                    }

                    break;
            }
        }
        #endregion
    }
}




