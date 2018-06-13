using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class CustomerMergerDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerMergerDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public CustomerMergerDtlViewModel(IAgentRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private string __TxtwCustName;
        public string TxtwCustName {
            get { return __TxtwCustName; }
            set { Set(() => TxtwCustName, ref __TxtwCustName, value); }
        }

        private UcPagerViewModel _UcPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetCustomerAgentCodeInResult> _CustomerAgentCodeInResult;
        public ObservableCollection<GetCustomerAgentCodeInResult> CustomerAgentCodeInResult {
            get { return _CustomerAgentCodeInResult; }
            set { Set(() => CustomerAgentCodeInResult, ref _CustomerAgentCodeInResult, value); }
        }

        private ObservableCollection<GetCustomerAgentCodeInResult> _CustomerAgentCodeInResultAndEmpty;
        public ObservableCollection<GetCustomerAgentCodeInResult> CustomerAgentCodeInResultAndEmpty {
            get { return _CustomerAgentCodeInResultAndEmpty; }
            set { Set(() => CustomerAgentCodeInResultAndEmpty, ref _CustomerAgentCodeInResultAndEmpty, value); }
        }


        private string __TxtwCName;
        public string TxtwCName {
            get { return __TxtwCName; }
            set { Set(() => TxtwCName, ref __TxtwCName, value); }
        }

        private bool __IsReadOnly;
        public bool IsReadOnly {
            get { return __IsReadOnly; }
            set { Set(() => IsReadOnly, ref __IsReadOnly, value); }
        }

        private int _SelectedIndex = -1;

        private GetCustomerAgentCodeInResult _SelectedCustomerAgentCodeInResult;
        public GetCustomerAgentCodeInResult SelectedCustomerAgentCodeInResult {
            get { return _SelectedCustomerAgentCodeInResult; }
            set { Set(() => SelectedCustomerAgentCodeInResult, ref _SelectedCustomerAgentCodeInResult, value); }
        }
        #endregion

        #region ICommand
        private ICommand _ChkSelected_CheckedCommand;
        public ICommand ChkSelected_CheckedCommand {
            get {
                if (_ChkSelected_CheckedCommand == null) {
                    _ChkSelected_CheckedCommand = new RelayCommand<object>((param) => ChkSelectedData(param));
                }
                return _ChkSelected_CheckedCommand;
            }
        }
        private ICommand _SelectionChangedCommand;
        public ICommand SelectionChangedCommand {
            get {
                if (_SelectionChangedCommand == null) {
                    _SelectionChangedCommand = new RelayCommand<object>((param) => SelectionChangedData(param));
                }
                return _SelectionChangedCommand;
            }
        }
        #endregion

        #region public function
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTOMERMERGERDTL;
            ModuleTitle = Lang.typeCUSTOMERMERGERDTL_Core;
            SetDtlTitleName(Lang.typeCUSTOMERMERGERDTL_Core);
            base.Set_ViewModel();
        }
        public override void Preload() {
            UcAgentCdVM = new UcAgentViewModel() { };
            base.Preload();
        }
        public override void Run_SearchCommand() {
            //LoadData();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_AddCommand();
        }
        #endregion

        #region private function
        private async void LoadData() {
            try {
                IsBusy = true;
                GetCustomerAgentCodeInRt pRt = new GetCustomerAgentCodeInRt();
                pRt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
                pRt.pCustCName = TxtwCustName;
                pRt.bPageNum = UcPagerVM.PageNum;
                pRt.bPageSize = UcPagerVM.PageSize;
                pRt.bSort = null;

                GetCustomerAgentCodeInRp _rp = new GetCustomerAgentCodeInRp();
                _rp = await _repository.GetCustomerAgentCodeIn(pRt);
                if (_rp.wRecordCount > 0) {
                    CustomerAgentCodeInResult = new ObservableCollection<GetCustomerAgentCodeInResult>(_rp.wLst);
                    CustomerAgentCodeInResultAndEmpty = new ObservableCollection<GetCustomerAgentCodeInResult>();
                    GetCustomerAgentCodeInResult _EmptyResult = new GetCustomerAgentCodeInResult() { RowID = 0, wCustCName = "" };
                    CustomerAgentCodeInResultAndEmpty.Add(_EmptyResult);
                    foreach (GetCustomerAgentCodeInResult obj in CustomerAgentCodeInResult) {
                        CustomerAgentCodeInResultAndEmpty.Add(obj);
                    }
                    _UcPagerVM.RecordCount = CustomerAgentCodeInResult.Select(s => s.wRecordCount).FirstOrDefault() ?? 0;
                } else {
                    _UcPagerVM.RecordCount = 0;
                    if (CustomerAgentCodeInResult != null) {
                        CustomerAgentCodeInResult.Clear();
                    }
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }

        private async void SaveData() {
            if (CustomerAgentCodeInResult != null) {
                Boolean _Master = false;
                Boolean _DuplicateMaster = false;
                List<GetCustomerAgentCodeInResult> _tmpCustomerSelected = CustomerAgentCodeInResult.Where(q => q.wSelected == "Y").ToList();
                List<GetCustomerAgentCodeInResult> _tmpCustomerMaster = CustomerAgentCodeInResult.Where(q => q.wMaster == "Y").ToList();
                if (_tmpCustomerSelected.Count != 0 && _tmpCustomerMaster.Count == 1) {
                    foreach (GetCustomerAgentCodeInResult scc in CustomerAgentCodeInResult) {
                        if (scc.wMaster == "Y" && _Master == true) {
                            _DuplicateMaster = true;
                        }
                        if (scc.wMaster == "Y") {
                            _Master = true;
                        }
                    }
                    string pMsg = "";

                    if (!string.IsNullOrEmpty(TxtwCName)) {
                        foreach (GetCustomerAgentCodeInResult scc in CustomerAgentCodeInResult) {
                            if (scc.wCustCName == TxtwCName.Trim()) {
                                pMsg = Lang.global_msgDuplicateCustNameC;
                            }
                        }
                    }
                    if (_DuplicateMaster == true) {
                        pMsg = Lang.global_msgDuplicateMaster;
                    }

                    if ((_SelectedIndex == 0 || (_SelectedIndex == -1)) && string.IsNullOrEmpty(TxtwCName)) {
                        pMsg = Lang.global_wMissingTargetName;
                    }
                    if (pMsg != "") {
                        ShowMessage(DialogType.Information, pMsg);
                    } else {
                        //AcsUtils.Busy(Lang.msgInfoPlsWait);
                        string _masterID = "";
                        string _sourceID = "";

                        foreach (GetCustomerAgentCodeInResult obj in CustomerAgentCodeInResult.Where(q => q.wMaster == "Y")) {
                            _masterID = obj.RowID.ToString();

                        }
                        foreach (GetCustomerAgentCodeInResult obj in CustomerAgentCodeInResult.Where(q => q.wSelected == "Y")) {
                            if (_sourceID == "") {
                                _sourceID = obj.RowID.ToString();
                            } else {
                                _sourceID = _sourceID + "," + obj.RowID.ToString();
                            }

                        }

                        string _LogDesc = "";
                        _LogDesc = "Customer RID:" + Lang.wCustCName + Environment.NewLine;
                        foreach (GetCustomerAgentCodeInResult obj in CustomerAgentCodeInResult.Where(q => q.wMaster == "N" && q.wSelected == "Y")) {
                            _LogDesc = _LogDesc + obj.RowID + "," + obj.wCustCName + Environment.NewLine;

                        }
                        foreach (GetCustomerAgentCodeInResult obj in CustomerAgentCodeInResult.Where(q => q.wMaster == "Y" && q.wSelected == "Y")) {
                            _LogDesc = _LogDesc + obj.RowID + "," + obj.wCustCName + Lang.global_MasterData + Environment.NewLine;

                        }
                        if (string.IsNullOrEmpty(TxtwCName)) {
                            _LogDesc = _LogDesc + "=>" + SelectedCustomerAgentCodeInResult.RowID + "," + SelectedCustomerAgentCodeInResult.wCustCName;
                        } else {
                            _LogDesc = _LogDesc + "=>" + TxtwCName;
                        }
                        //Wcf _wcf = new Wcf();
                        //_wcf.ExecCustomerMerger(_sourceID, cbAgent.SelectedValue.ToString(), _masterID, tbCName.Text, pUpdateUserRid, ucAgent.BindingAgentCodeIn.ToString(), _LogDesc).Completed += ddsSaveCompleted;

                        SetCustomerMergerRt _rt = new SetCustomerMergerRt();
                        _rt.pSourceID = _sourceID;
                        _rt.pTargetID = SelectedCustomerAgentCodeInResult.RowID.ToString();
                        _rt.pMasterID = _masterID;
                        _rt.pCustCName = TxtwCName;
                        _rt.pUpdBy = (base.UpdateUserRid ?? 0).ToString();
                        SetCustomerMergerRp _rtn = await _repository.SetCustomerMerger(_rt);
                        if (_rtn.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            LoadData();//这里执行成功之后重新获取
                            base.Run_CloseCommand();
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                        }

                        //這裡還差SetTranLog,記得加上
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgSelectedMaster);
                }
            }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    LoadData();
                    break;
            }
        }

        private void ChkSelectedData(object pRecord) {
            if (pRecord is GetCustomerAgentCodeInResult) {
                GetCustomerAgentCodeInResult _pr = pRecord as GetCustomerAgentCodeInResult;
                foreach (GetCustomerAgentCodeInResult obj in CustomerAgentCodeInResult.Where(q => q.wMaster == "Y")) {
                    if (obj != _pr)
                        obj.wMaster = "N";
                }
                _pr.wSelected = "Y";
            }
        }

        private void SelectionChangedData(object pRecord) {
            if (pRecord is int) {
                _SelectedIndex = Convert.ToInt32(pRecord);
                if (_SelectedIndex == 0) {
                    IsReadOnly = false;
                } else {
                    IsReadOnly = true;
                    TxtwCName = "";
                }

            }
        }

        #endregion
    }
}
