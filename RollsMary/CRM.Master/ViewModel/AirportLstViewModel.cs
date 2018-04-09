using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
using CRM.Share.Global.OptionLst;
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
    public class AirportLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AirportLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository __repository;
        private string __codeKey;
        private string __cNameKey;
        private string __eNameKey;
        private string __cityKey;
        private char? __statusKey;
        #endregion private properties


        private UcPagerViewModel __UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    //__UcPagerVM.PageSize =999;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public AirportLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AIRPORTLST;
            ModuleTitle = "AIRPORTLST";
            TitleName = Lang.typeAIRPORTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            GetFilterResult(true);
            //LoadAirportData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private ObservableCollection<Option> __airportCityLst;
        public ObservableCollection<Option> AirportCityLst {
            get { return this.__airportCityLst; }
            set {
                Set(() => AirportCityLst, ref __airportCityLst, value);
                RaisePropertyChanged("AirportCityLst");
            }
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }

            GetFilterResult(true);
            LoadAirportData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();

            GetFilterResult(false);
            SearchStr_Org = __spvm.GetSearchStr();
            __UcPagerVM.PageNum = 1;
            //LoadAirportData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = AirportData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.AIRPORTDTL };
            CreatePopup(typeof(AirportDtlView), "", _param, true, ActionType.UPDATE);
            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region Command

        #region RemoveAirportCommand

        #region EditAirportCommand
        private ICommand _editAirport;
        public ICommand editAirport {
            get {
                if (_editAirport == null) {
                    _editAirport = new RelayCommand<object>((param) => EditAirport(param));
                }
                return _editAirport;
            }
        }
        private void EditAirport(object pRecord) {
            GetAirportResult _result = pRecord as GetAirportResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.AIRPORTDTL };
            CreatePopup(typeof(AirportDtlView), "", _param, true, ActionType.UPDATE);
            LoadAirportData();
        }
        #endregion

        private ICommand __removeAirport;
        public ICommand removeAirport {
            get {
                if (__removeAirport == null)
                    __removeAirport = new RelayCommand<object>((param) => RemoveAirport(param));
                return __removeAirport;
            }
        }

        private void RemoveAirport(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private void OnDeleteData(GetAirportResult pRecord) {
            IsBusy = true;
            try {
                GetAirportResult result = pRecord;
                List<SetAirportResult> list = new List<SetAirportResult>();
                list.Add(
                    new SetAirportResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetAirportRt rt = new SetAirportRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                var _rp = __repository.SetAirport(rt, ActionType.DELETE);
                if (_rp?.msg == "OK") {
                    //机场更新 static AirportList 要重新Load 更新 AirportList
                    AirportLst.ClearAirportLst();
                    ShowMessage(DialogType.Information, string.Format("{0} - {1}", "Airport Delete", Lang.global_msgDelSuccess));
                    LoadAirportData();
                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Airport Delete", _rp?.msg));
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Airport Delete", ex.Message));
            } finally {
                IsBusy = false;
            }
        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetAirportResult);
        }
        #endregion
        #endregion

        #endregion

        #endregion

        private bool __isReturnBusy = false;
        public bool IsReturnBusy {
            get { return __isReturnBusy; }
            set { Set(() => IsReturnBusy, ref __isReturnBusy, value); }
        }

        #region Data Binding
        private ObservableCollection<GetAirportResult> __AirportData;
        public ObservableCollection<GetAirportResult> AirportData {
            get { return __AirportData; }
            set { Set(() => AirportData, ref __AirportData, value); }
        }

        #endregion

        #region Function
        private async void LoadAirportData() {
            IsBusy = true;
            try {
                GetAirportRt _rt = new GetAirportRt() {
                    pCode = __codeKey,
                    pCName = __cNameKey,
                    pEName = __eNameKey,
                    pCity = __cityKey,
                    pStatus = __statusKey,
                    pLangcd = LoginInfo.wUsrSysLang,
                    bPageNum = __UcPagerVM.PageNum,
                    bPageSize = __UcPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetAirportRp _u = await __repository.GetAirportAsync(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetAirportResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCName).ToArray();
                            } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCity_DESC|") == 0) { //wCity
                                _lst = _lst.OrderByDescending(s => s.wCity).ToArray();
                            } else if (_sort.IndexOf("|wCity|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCity).ToArray();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                                _lst = _lst.OrderByDescending(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        AirportData = new ObservableCollection<GetAirportResult>(_lst);
                        __UcPagerVM.RecordCount = AirportData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (AirportData != null)
                            AirportData.Clear();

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
                StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS", false);
                StatusLst.Insert(0, new Option() { Title = string.Empty, Key = " " });
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadFilterDropDown() {
            AirportCityLst = Helper.Utils.GetLookupList("CITY");

        }

        private void GetFilterResult(bool pIsInit) {
            __codeKey = null;
            __cNameKey = null;
            __eNameKey = null;
            __cityKey = null;
            __statusKey = null;

            if (!pIsInit) {
                __codeKey = __spvm.wText1;
                __cNameKey = __spvm.wText2;
                __eNameKey = __spvm.wText3;
                __cityKey = __spvm.UcList1VM.Key;
                __statusKey = char.Parse(__spvm.UcList2VM.Key);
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

                    LoadFilterDropDown();
                    LoadStatus();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wCode
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text2,
                            pSeq = 2,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wCName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.Text3,
                            pSeq = 3,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pText_Text = Lang.wEName
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pUcList_ItemListName = Lang.wCity,
                            pVisibility = true,
                            pSeq = 4,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemList = AirportCityLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList2,
                            pSeq = 5,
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
        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadAirportData();
                    }

                    break;
            }
        }


        #endregion
    }
}






