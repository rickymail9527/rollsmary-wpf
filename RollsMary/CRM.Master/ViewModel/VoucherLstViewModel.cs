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
    public class VoucherLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VoucherLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties
        private IMasterRepository _repository;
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

        public VoucherLstViewModel(IMasterRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VOUCHERLST;
            ModuleTitle = "VOUCHERLST";
            TitleName = Lang.typeVOUCHERLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {

            //Set_CommandEnable(CommandLst.SearchCommand, true);
            //Set_CommandEnable(CommandLst.ResetCommand, true);
            //Set_CommandEnable(CommandLst.AddCommand, true);
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);
            LoadVoucherData();
            base.Preload();
        }

        #region Command

        #region ResetCommand
        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadVoucherData();
            base.Run_ResetCommand();
        }
        #endregion

        #region SearchCommand
        public override bool Before_SearchCommand() {
            SearchStr = __spvm.GetSearchStr();
            //__PageAgentCodeIn = __spvm.UcAgentCodeVM.wAgentCodeIn;

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            __UcPagerVM.PageNum = 1;
            //LoadVoucherData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {

            //ModelBase _param = new ModelBase() { bData = team, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.TEAMMEMBERDTL, bRowID = (pRecord as GetTeamListResult).RowId };
            ModelBase _param = new ModelBase() { bData = VoucherData, bActionType = ActionType.INSERT, bFunctionCd = ViewModelCode.VOUCHERDTL };

            //CreatePage(typeof(VoucherDtlView).Module.Name, typeof(VoucherDtlView).FullName, _param.bFunctionCd, _param, _param.bActionType);
            CreatePopup(typeof(VoucherDtlView), "", _param, true, _param.bActionType);

            LoadVoucherData();
            base.Run_AddCommand();
        }

        #endregion

        #region PassportIssuedCommand

        #region RemoveVoucherCommand
        private ICommand _removeVoucher;
        public ICommand removeVoucher {
            get {
                if (_removeVoucher == null)
                    _removeVoucher = new RelayCommand<object>((param) => RemoveVoucher(param));
                return _removeVoucher;
            }
        }

        private void RemoveVoucher(object pRecord) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = pRecord });
            }
        }
        #endregion

        private void OnDeleteData(GetVoucher_MasterResult pRecord) {
            IsBusy = true;
            try {
                GetVoucher_MasterResult result = pRecord;
                List<SetVoucherResult> list = new List<SetVoucherResult>();
                list.Add(
                    new SetVoucherResult {
                        RowID = result.RowID,
                        wVoucherStatus = 'C',
                        wStatus = 'T',
                        wUpdBy = base.UpdateUserRid ?? 0
                    });
                SetVoucherRt rt = new SetVoucherRt();
                rt.pLst = list.ToArray();
                rt.bActionType = 'D';
                _repository.SetVoucher(rt, ActionType.DELETE);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Voucher Delete", ex.Message));
            } finally {
                IsBusy = false;
            }

            LoadVoucherData();
        }

        #region ProcessAction
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteData(pParam.bData as GetVoucher_MasterResult);
        }
        #endregion

        #endregion

        #region EditVoucherCommand
        private ICommand _editVoucher;
        public ICommand editVoucher {
            get {
                if (_editVoucher == null) {
                    _editVoucher = new RelayCommand<object>((param) => EditVoucher(param));
                }
                return _editVoucher;
            }
        }
        private void EditVoucher(object pRecord) {
            GetVoucher_MasterResult _result = pRecord as GetVoucher_MasterResult;
            ModelBase _param = new ModelBase() { bRowID = _result.RowID, bData = _result, bActionType = ActionType.UPDATE, bFunctionCd = ViewModelCode.VOUCHERDTL };
            CreatePopup(typeof(VoucherDtlView), "", _param, true, ActionType.UPDATE);
            LoadVoucherData();
        }
        #endregion

        #endregion

        private ObservableCollection<Option> _counterLst;
        public ObservableCollection<Option> CounterLst {
            get { return this._counterLst; }
            set {
                Set(() => CounterLst, ref _counterLst, value);
            }
        }

        private ObservableCollection<Option> __compLineGrpLst;
        public ObservableCollection<Option> CompLineGrpLst {
            get { return this.__compLineGrpLst; }
            set {
                Set(() => CompLineGrpLst, ref __compLineGrpLst, value);
            }
        }

        private ObservableCollection<Option> __voucherTypeLst;
        public ObservableCollection<Option> VoucherTypeLst {
            get { return this.__voucherTypeLst; }
            set {
                Set(() => VoucherTypeLst, ref __voucherTypeLst, value);
            }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this.__statusLst; }
            set {
                Set(() => StatusLst, ref __statusLst, value);
            }
        }

        private bool _IsReturnBusy = false;
        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        public bool IsChinese {
            get { return SysInfo.LANGUAGE.Equals("CHN_T"); }
        }

        #region Data Binding
        private ObservableCollection<GetVoucher_MasterResult> __VoucherData;
        public ObservableCollection<GetVoucher_MasterResult> VoucherData {
            get { return __VoucherData; }
            set { Set(() => VoucherData, ref __VoucherData, value); }
        }
        #endregion

        char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        #region Function
        private async void LoadVoucherData() {

            IsBusy = true;
            try {

                GetVoucherRp _u = await _repository.GetVoucherAsync(new GetVoucherRt {
                    pCounterRID = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "0" : __spvm.UcList1VM.Key),
                    pCorpordateRID = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList2VM.Key) ? "0" : __spvm.UcList2VM.Key),
                    pVoucherRefNo = Convert.ToInt64(string.IsNullOrEmpty(__spvm.wText2) ? "0" : __spvm.wText2),
                    pVoucherType = __spvm.UcList3VM.Key,
                    pStatus = Convert.ToChar(string.IsNullOrEmpty(__spvm.UcList4VM.Key) ? " " : __spvm.UcList4VM.Key),
                    bPageSize = __UcPagerVM.PageSize,
                    bPageNum = __UcPagerVM.PageNum,
                    bLangCd = LoginInfo.wUsrSysLang
                });

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        GetVoucher_MasterResult[] _lst = _u.wLst;
                        string _sort = __UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wSellingCounter_DESC|") == 0) {//wCounterCName
                                _lst = _lst.OrderByDescending(s => s.wCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wSellingCounter|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wLineGrp_DESC|") == 0) {//wCorporateCName
                                _lst = _lst.OrderByDescending(s => s.wCorporateCName).ToArray();
                            } else if (_sort.IndexOf("|wLineGrp|") == 0) {
                                _lst = _lst.OrderBy(s => s.wCorporateCName).ToArray();
                            } else if (_sort.IndexOf("|txtNumber_DESC|") == 0) { //wVoucherRefNo
                                _lst = _lst.OrderByDescending(s => s.wVoucherRefNo).ToArray();
                            } else if (_sort.IndexOf("|txtNumber|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherRefNo).ToArray();
                            } else if (_sort.IndexOf("|wType_DESC|") == 0) { //wVoucherType
                                _lst = _lst.OrderByDescending(s => s.wVoucherType).ToArray();
                            } else if (_sort.IndexOf("|wType|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherType).ToArray();
                            } else if (_sort.IndexOf("|wValue_DESC|") == 0) { //wVoucherValueStr
                                _lst = _lst.OrderByDescending(s => s.wVoucherValueStr).ToArray();
                            } else if (_sort.IndexOf("|wValue|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherValueStr).ToArray();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                                _lst = _lst.OrderByDescending(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                _lst = _lst.OrderBy(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                _lst = _lst.OrderByDescending(s => s.wVoucherStatus).ToArray();
                            } else if (_sort.IndexOf("wStatus|") == 0) {
                                _lst = _lst.OrderBy(s => s.wVoucherStatus).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName_DESC|") == 0) { //wUpdBy
                                _lst = _lst.OrderByDescending(s => s.wUpdByCName).ToArray();
                            } else if (_sort.IndexOf("|wUpdByCName|") == 0) {
                                _lst = _lst.OrderBy(s => s.wUpdByCName).ToArray();
                            }
                        }
                        VoucherData = new ObservableCollection<GetVoucher_MasterResult>(_lst);
                        __UcPagerVM.RecordCount = VoucherData.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                        if (__spvm != null) {
                            __spvm.ShowShortSearchPanel();
                        }

                    } else {
                        __UcPagerVM.RecordCount = 0;
                        if (VoucherData != null)
                            VoucherData.Clear();

                        __UcPagerVM.RecordCount = 0;
                        ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wVoucher, Lang.global_msgNoRecord));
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

        private void LoadCounterData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                GetServiceCounterRp _u = _repository.GetServiceCounter(new GetServiceCounterRt() {
                    @pDefaultHotelCode = "",
                    @pName = "",
                    @pStatus = ' ',
                    bPageSize = 999
                });
                list.Add(new Option { Title = string.Empty, Key = "0" });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetServiceCounterResult result in _u.wLst.Where(x => x.wStatus.Equals('A')))
                        list.Add(new Option { Title = result.wCode + " - " + result.wName, Key = result.RowID.ToString() });
                }
                CounterLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadCompanyLineGrp() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                GetCmpLineGrpRp _u = _repository.GetCmpLineGrp();
                list.Add(new Option { Title = string.Empty, Key = "0" });
                if (_u.msg.Equals("OK") && _u.wRecordCount > 0) {
                    foreach (GetCompanyLineGrp_MasterResult result in _u.wLst) {
                        string name;
                        if (LoginInfo.wUsrSysLang.ToLower() == "en-gb") {
                            name = result.wLineGrpCompEName;
                            if (string.IsNullOrEmpty(name))
                                name = result.wLineGrpCompCName;
                        } else {
                            name = result.wLineGrpCompCName;
                            if (string.IsNullOrEmpty(name))
                                name = result.wLineGrpCompEName;
                        }

                        list.Add(new Option { Title = name, Key = result.RowID.ToString() });
                    }
                }
                CompLineGrpLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void LoadVoucherTypeList() {
            VoucherTypeLst = Helper.Utils.GetLookupList("VOUCHER_TYPE");
        }

        private void LoadStatus() {
            StatusLst = Helper.Utils.GetLookupList("VOUCHER_STATUS", true);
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

                    LoadCounterData();
                    LoadCompanyLineGrp();
                    LoadVoucherTypeList();
                    LoadStatus();
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wSellingCounter,
                            pUcList_ItemList = CounterLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox

                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList2,
                           pSeq = 2,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pUcList_ItemListName = Lang.wLineGrp,
                           pUcList_ItemList = CompLineGrpLst.ToList(),
                           pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                           pUcList_ShowType = UcListShowType.ComboBox

                       });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.Text2,
                           pSeq = 3,
                           pVisibility = true,
                           pParentPanel = ParentPanel.NormalPanel,
                           pText_Text = Lang.wVoucher + " " + Lang.txtNumber

                       });
                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList3,
                            pSeq = 4,
                            pVisibility = true,
                            pUcList_ItemListName = string.Concat(Lang.wVoucher, " ", Lang.wType),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ItemList = VoucherTypeLst.ToList(),//CRMVoucherTypeLst.OptionsAll,
                            pUcList_ShowType = UcListShowType.ComboBox
                        });

                    __spvm.SearchPanelModel.Add(
                       new SearchPanelModel {
                           pControl = SearchControl.UcList4,
                           pUcList_ItemListName = Lang.wStatus,
                           pVisibility = true,
                           pSeq = 5,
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
                    LoadVoucherData();
                    break;
            }
        }

        #endregion
    }
}
