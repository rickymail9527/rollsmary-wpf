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
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {

    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class ServiceCounterLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            __spvm.Cleanup();
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ServiceCounterLstViewModel>(TypeKey);
            /**************************************************************/
        }

        private char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        private string __key1 = "";
        private string __key2 = "";

        private ObservableCollection<GetServiceCounterResult> __ServiceCounterData;
        public ObservableCollection<GetServiceCounterResult> ServiceCounterData {
            get { return __ServiceCounterData; }
            set { Set(() => ServiceCounterData, ref __ServiceCounterData, value); }
        }

        //Search Panel Binding
        private SearchPanelViewModel __spvm;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadRegionData();
                    LoadHotelCode();
                    LoadStatusData();
                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList1,
                           pUcList_ItemListName = Lang.wDefaultHotelCode,
                           pVisibility = true,
                           pSeq = 2,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = HotelCodeLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList2,
                           pUcList_ItemListName = Lang.wRegion,
                           pVisibility = true,
                           pSeq = 1,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemList = RegionLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox
                       });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text1,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.wName
                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList3,
                          pSeq = 4,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcList_ItemListName = Lang.wStatus,
                          pUcList_ItemList = StatusLst.ToList(),
                          pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                          pUcList_ShowType = UcListShowType.ComboBox
                      });

                    __spvm.UcList2VM.PropertyChanged -= UcList2VM_PropertyChanged;
                    __spvm.UcList2VM.PropertyChanged += UcList2VM_PropertyChanged;
                }
                return __spvm;
            }
        }
        private void UcList2VM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            __key2 = __spvm.UcList2VM.Key;
            LoadHotelCode();
            __spvm.UcList1VM.ItemList = HotelCodeLst.ToList();
        }

        private string __statusKey3 = " ";

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private string __txt1 = "";

        private ICommand __commandDoubleClick;
        public ICommand CommandDoubleClick {
            get {
                if (__commandDoubleClick == null) {
                    __commandDoubleClick = new RelayCommand<object>((param) => EditServiceCounter(param));
                }
                return __commandDoubleClick;
            }
        }

        private ICommand __editServiceCounter;
        public ICommand editServiceCounter {
            get {
                if (__editServiceCounter == null) {
                    __editServiceCounter = new RelayCommand<object>((param) => EditServiceCounter(param));
                }
                return __editServiceCounter;
            }
        }

        private ObservableCollection<Option> __hotelCodeLst;
        public ObservableCollection<Option> HotelCodeLst {
            get { return this.__hotelCodeLst; }
            set {
                Set(() => HotelCodeLst, ref __hotelCodeLst, value);
                RaisePropertyChanged("HotelCodeLst");
            }
        }

        private bool __IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return __IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref __IsReturnBusy, value); }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        private ICommand __removeServiceCounter;
        public ICommand removeServiceCounter {
            get {
                if (__removeServiceCounter == null)
                    __removeServiceCounter = new RelayCommand<object>((param) => RemoveServiceCounter(param));
                return __removeServiceCounter;
            }
        }

        private IMasterRepository __repository;

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel();
                    // _UcPagerVM.PageSize = 999;
                    __ucPagerVM.PageNum = 1;
                    __ucPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __ucPagerVM;
            }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        public ServiceCounterLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    if (SearchStr_Org != __spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadServiceCounterData();
                    }

                    break;
            }
        }

        private void EditServiceCounter(object pRecord) {
            GetServiceCounterResult _result = pRecord as GetServiceCounterResult;

            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.SERVICECOUNTERDTL };

            CreatePopup(typeof(ServiceCounterDtlView), "", _param, true, ActionType.UPDATE);
            LoadServiceCounterData();
        }

        private void LoadHotelCode() {
            ObservableCollection<Option> _hotelCodeList = new ObservableCollection<Option>();
            _hotelCodeList.Add(new Option { Title = string.Empty, Key = "0" });

            if (!string.IsNullOrEmpty(__key2)) {
                var _list = CRM.Share.Global.OptionLst.HotelLst.GetHotelLst()?.Where(item => item.wDescr == __key2);
                if (_list != null)
                    _hotelCodeList.AddRange(_list);

                HotelCodeLst = _hotelCodeList;
            } else {
                HotelCodeLst = _hotelCodeList;
            }

        }
        private void LoadStatusData() {
            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");
        }
        private void LoadRegionData() {
            IsBusy = true;
            try {
                RegionLst = new ObservableCollection<Option>(Helper.Utils.GetLookupList("REGION").OrderBy(i => i.Title));
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadServiceCounterData() {
            IsBusy = true;
            try {
                GetServiceCounterRt _rt = new GetServiceCounterRt() {
                    pDefaultHotelCode = string.IsNullOrEmpty(__key1) || __key1 == "0" ? "" : __key1,
                    pRegion = string.IsNullOrEmpty(__key2) || __key2 == "0" ? "" : __key2,
                    pName = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pStatus = string.IsNullOrWhiteSpace(__statusKey3) ? ' ' : __statusKey3.ToCharArray()[0],
                    bPageNum = __ucPagerVM.PageNum,
                    bPageSize = __ucPagerVM.PageSize,
                    bIp = LoginInfo.wCurrentIp
                };
                GetServiceCounterRp _u = await __repository.GetServiceCounterAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetServiceCounterResult[] _lst = _u.wLst;
                        string _sort = __ucPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wSmsRoomID_DESC|") == 0) {//wSmsRoomID
                                _lst = _lst.OrderByDescending(s => s.wSmsRoomID).ToArray();
                            } else if (_sort.IndexOf("|wSmsRoomID|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSmsRoomID).ToArray();
                            } else if (_sort.IndexOf("|wCName_DESC|") == 0) {//wCName
                                _lst = _lst.OrderByDescending(s => s.wRollexCompNo).ToArray();
                            } else if (_sort.IndexOf("|wCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRollexCompNo).ToArray();
                            } else if (_sort.IndexOf("|wRegion_DESC|") == 0) { //wRegion
                                _lst = _lst.OrderByDescending(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wRegion|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRegion).ToArray();
                            } else if (_sort.IndexOf("|wDefaultHotelCode_DESC|") == 0) { //wDefaultHotelCode
                                _lst = _lst.OrderByDescending(s => s.wDefaultHotelCode).ToArray();
                            } else if (_sort.IndexOf("|wDefaultHotelCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wDefaultHotelCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode_DESC|") == 0) { //wCurrCode
                                _lst = _lst.OrderByDescending(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wCurrCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCurrCode).ToArray();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                                _lst = _lst.OrderByDescending(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                            //else if (_sort.IndexOf("|wSeqNo_DESC|") == 0)
                            //{ //wSeqNo
                            //    _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            //}
                            //else if (_sort.IndexOf("|wSeqNo|") == 0)
                            //{
                            //    _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            //}
                        }
                        ServiceCounterData = new ObservableCollection<GetServiceCounterResult>(_lst);
                        __ucPagerVM.RecordCount = ServiceCounterData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        __ucPagerVM.RecordCount = 0;
                        if (ServiceCounterData != null)
                            ServiceCounterData.Clear();

                        __ucPagerVM.RecordCount = 0;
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

        private void OnDeleteData(GetServiceCounterResult pRecord) {
            IsBusy = true;
            try {
                GetServiceCounterResult _result = pRecord;

                ActionStrCounterSubRt _actionResult = new ActionStrCounterSubRt();
                _actionResult.pServiceCounterResult = new SetServiceCounterResult {
                    RowID = _result.RowID,
                    wCode = _result.wCode,
                    wName = _result.wName,
                    wSmsRoomID = _result.wSmsRoomID,
                    wRegion = _result.wRegion,
                    wRollexCompNo = _result.wRollexCompNo,
                    wDefaultHotelCode = _result.wDefaultHotelCode,
                    wCurrCode = _result.wCurrCode,
                    wRemark = _result.wRemark,
                    wStatus = _result.wStatus,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                };

                _actionResult.pServiceCounterContacts = SetServiceCounterContacts(_result.RowID);

                ParamIn.bActionType = ActionType.DELETE;

                ActionStrCounterRt _rt = new ActionStrCounterRt();
                _rt.bIp = LoginInfo.wCurrentIp;
                _rt.pResult = _actionResult;
                _rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                _rt.bMainCompNo = LoginInfo.wCompMainNo;

                ActionStrCounterRp _rp = __repository.ActionServiceCounter(_rt, ParamIn.bActionType);
                if (!_rp.msg.Equals("OK")) {
                    ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Service Counter Details", ParamIn.bActionType.ToString(), _rp.msg));
                } else {
                    //当服務櫃臺有更新，則要重新Load 服務櫃臺
                    CRM.Share.Global.OptionLst.ServiceCounterLst.ClearServiceCounterLst();

                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadServiceCounterData();
        }

        private void RemoveServiceCounter(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }

        private SetServiceCounterContactResult[] SetServiceCounterContacts(long pStrCounterId) {
            GetServiceCounterContactRp _u = __repository.GetServiceCounterContact(new GetServiceCounterContactRt {
                wSeriverCounterRid = pStrCounterId,
                bIp = LoginInfo.wCurrentIp
            });

            List<SetServiceCounterContactResult> _pLst = new List<SetServiceCounterContactResult>();

            foreach (GetServiceCounterContactResult item in _u.wLst) {
                _pLst.Add(new SetServiceCounterContactResult {
                    RowID = item.RowID,
                    wSeriverCounterRid = item.wSeriverCounterRid,
                    wDepartmentCode = item.wDepartmentCode,
                    wContactType = item.wContactType,
                    wTel = item.wTel,
                    wEmail = item.wEmail,
                    wIsUsingApp = item.wIsUsingApp,
                    wSeqNo = item.wSeqNo,
                    wUpdBy = base.UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                });
            }
            return _pLst.ToArray();
        }

        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            //LoadServiceCounterData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetServiceCounterResult);
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = ServiceCounterData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.SERVICECOUNTERDTL };

            CreatePopup(typeof(ServiceCounterDtlView), "", _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __key1 = "";
            __key2 = "";
            __txt1 = "";
            __statusKey3 = " ";

            LoadServiceCounterData();
            base.Run_ResetCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();

            __key1 = __spvm.UcList1VM.Key;
            __key2 = __spvm.UcList2VM.Key;
            __txt1 = __spvm.wText1;
            __statusKey3 = __spvm.UcList3VM.Key;

            __ucPagerVM.PageNum = 1;
            //LoadServiceCounterData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.SERVICECOUNTERLST;
            ModuleTitle = "SERVICECOUNTERLST";
            TitleName = Lang.typeSERVICECOUNTERLST_Core;
            base.Set_ViewModel();
        }
    }
}