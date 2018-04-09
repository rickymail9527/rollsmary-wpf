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
    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class TicketCollectionPointLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TicketCollectionPointLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
        #endregion private properties

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    // _UcPagerVM.PageSize = 999;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        public TicketCollectionPointLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTLST;
            ModuleTitle = "CRMTICKETCOLLECTIONPOINTLST";
            TitleName = Lang.typeCRMTICKETCOLLECTIONPOINTLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            //LoadTicketCollectionPointData();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            __txt1 = "";
            __txt2 = "";
            __statusKey1 = " ";
            LoadTicketCollectionPointData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            //SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            SearchStr_Org = __spvm.GetSearchStr();
            __txt1 = __spvm.wText1;
            __txt2 = __spvm.wText2;
            __statusKey1 = __spvm.UcList1VM.Key;

            _UcPagerVM.PageNum = 1;
            //LoadTicketCollectionPointData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            ModelBase _param = new ModelBase() { bData = TicketCollectionPointData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTDTL };

            CreatePopup(typeof(TicketCollectionPointDtlView), "", _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        #endregion

        #region PassportIssuedCommand




        #region RemoveTicketCollectionPointCommand

        #region EditTicketCollectionPointCommand
        private ICommand _editTicketCollectionPoint;
        public ICommand editTicketCollectionPoint {
            get {
                if (_editTicketCollectionPoint == null) {
                    _editTicketCollectionPoint = new RelayCommand<object>((param) => EditTicketCollectionPoint(param));
                }
                return _editTicketCollectionPoint;
            }
        }
        private void EditTicketCollectionPoint(object pRecord) {
            GetTicketCollectionPoint_MasterResult result = pRecord as GetTicketCollectionPoint_MasterResult;

            ModelBase _param = new ModelBase() { bRowID = result.RowID, bData = result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.CRMTICKETCOLLECTIONPOINTDTL };

            CreatePopup(typeof(TicketCollectionPointDtlView), "", _param, true, ActionType.UPDATE);
            LoadTicketCollectionPointData();
        }
        #endregion

        private ICommand _removeTicketCollectionPoint;
        public ICommand removeTicketCollectionPoint {
            get {
                if (_removeTicketCollectionPoint == null)
                    _removeTicketCollectionPoint = new RelayCommand<object>((param) => RemoveTicketCollectionPoint(param));
                return _removeTicketCollectionPoint;
            }
        }

        private void RemoveTicketCollectionPoint(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetTicketCollectionPoint_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetTicketCollectionPoint_MasterResult result = pRecord;
                List<SetTicketCollectionPointResult> list = new List<SetTicketCollectionPointResult>();
                list.Add(
                    new SetTicketCollectionPointResult {
                        RowID = result.RowID,
                        wStatus = 'A',
                        wIsFerryTic = 'Y',
                        wIsAirTic = 'Y',
                        wIsCheckInService = 'Y',
                        wIsShowTic = 'Y',
                        wIsVisa = 'Y',
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wCode = result.wCode
                    });
                SetTicketCollectionPointRt rt = new SetTicketCollectionPointRt();
                rt.bIp = LoginInfo.wCurrentIp;
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                var _rp = _repository.SetTicketCollectionPoint(rt, ActionType.DELETE);

                if (_rp?.msg == "OK") {
                    CRM.Share.Global.OptionLst.TicketCollectionPointLst.ClearTicketCollectionPointLst();//取票地点有更新，则清空重新Load 取票地点
                    ShowMessage(DialogType.Information, string.Format("{0} - {1}", "Service Counter Delete", Lang.global_msgDelSuccess));
                    LoadTicketCollectionPointData();

                } else {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", _rp?.msg));
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Service Counter Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

        }


        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetTicketCollectionPoint_MasterResult);
        }
        #endregion

        #endregion

        #endregion

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        #region Data Binding
        private ObservableCollection<GetTicketCollectionPoint_MasterResult> __TicketCollectionPointData;
        public ObservableCollection<GetTicketCollectionPoint_MasterResult> TicketCollectionPointData {
            get { return __TicketCollectionPointData; }
            set { Set(() => TicketCollectionPointData, ref __TicketCollectionPointData, value); }
        }

        #endregion

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        #region Function
        private string __txt1 = "";
        private string __txt2 = "";
        private string __statusKey1 = " ";

        private async void LoadTicketCollectionPointData() {

            IsBusy = true;
            try {
                GetTicketCollectionPointRt _rt = new GetTicketCollectionPointRt() {
                    pwCode = string.IsNullOrEmpty(__txt1) ? "" : __txt1,
                    pName = string.IsNullOrEmpty(__txt2) ? "" : __txt2,
                    pStatus = string.IsNullOrWhiteSpace(__statusKey1) ? ' ' : __statusKey1.ToCharArray()[0],
                    bPageNum = _UcPagerVM.PageNum,
                    bPageSize = _UcPagerVM.PageSize,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetTicketCollectionPointRp _u = await _repository.GetTicketCollectionPointAsync(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetTicketCollectionPoint_MasterResult[] _lst = _u.wLst;
                        string _sort = _UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wCode_DESC|") == 0) {//wCode
                                _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wCode|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCode).ToArray();
                            } else if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                                _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wName).ToArray();
                            } else if (_sort.IndexOf("|wIsHotel_DESC|") == 0) { //wIsHotel
                                _lst = _lst.OrderByDescending(s => s.wHasFerryTic).ToArray();
                            } else if (_sort.IndexOf("|wIsHotel|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHasFerryTic).ToArray();
                            } else if (_sort.IndexOf("|wIsAirTic_DESC|") == 0) {//wIsAirTic
                                _lst = _lst.OrderByDescending(s => s.wHasAirTic).ToArray();
                            } else if (_sort.IndexOf("|wIsAirTic|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHasAirTic).ToArray();
                            } else if (_sort.IndexOf("|wIsShowTic_DESC|") == 0) { //wIsShowTic
                                _lst = _lst.OrderByDescending(s => s.wHasCheckInService).ToArray();
                            } else if (_sort.IndexOf("|wIsShowTic|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHasCheckInService).ToArray();
                            } else if (_sort.IndexOf("|wIsShowTic_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wHasShowTic).ToArray();
                            } else if (_sort.IndexOf("|wIsShowTic|") == 0) {
                                _lst = _lst.OrderBy(s => s.wHasShowTic).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wStatus).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                                _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                                _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }

                        }
                        TicketCollectionPointData = new ObservableCollection<GetTicketCollectionPoint_MasterResult>(_lst);
                        _UcPagerVM.RecordCount = TicketCollectionPointData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }
                    } else {
                        _UcPagerVM.RecordCount = 0;
                        if (TicketCollectionPointData != null)
                            TicketCollectionPointData.Clear();

                        _UcPagerVM.RecordCount = 0;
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
                          pControl = SearchControl.Text1,
                          pSeq = 2,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pText_Text = Lang.wCode

                      });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text2,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.wName

                       });

                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcList1,
                          pSeq = 4,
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
                        LoadTicketCollectionPointData();
                    }

                    break;
            }
        }

        #endregion
    }

}
