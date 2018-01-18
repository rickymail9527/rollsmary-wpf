using CRM.Share.Service;
using CRM.Share.ShareService;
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
using System.Windows.Input;

namespace CRM.Share.ViewModel {

    /// <summary>
    /// CRM > 基本管理 > 證件簽發地管理
    /// </summary>
    public class eVoucherLstViewModel : ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__UcPagerVM != null) {
                __UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                __UcPagerVM.Cleanup();
            }
            if (__spvm != null) {
                __spvm.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<eVoucherLstViewModel>(TypeKey);
            /**************************************************************/
        }

        #region private properties

        private IShareRepository __repository;

        #endregion private properties

        private UcPagerViewModel __UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (__UcPagerVM == null) {
                    __UcPagerVM = new UcPagerViewModel();
                    __UcPagerVM.PageSize = 20;
                    __UcPagerVM.PageNum = 1;
                    __UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return __UcPagerVM;
            }
        }

        public eVoucherLstViewModel(IShareRepository pRepository) {
            __repository = pRepository;
            VoucherLstData = new List<GetVoucherResult>();
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VOUCHERLST;
            ModuleTitle = "VOUCHERLST";

            TitleName = Lang.typeVOUCHERLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Default Service Counter
            __spvm.UcList1VM.SelectedValue = LoginInfo.wServiceCounterRid.ToString();

            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            LoadVoucherData();
            base.Preload();
        }

        private ObservableCollection<Option> _counterLst;

        public ObservableCollection<Option> CounterLst {
            get { return this._counterLst; }
            set {
                Set(() => CounterLst, ref _counterLst, value);
                RaisePropertyChanged("CounterLst");
            }
        }

        public override void Run_SearchCommand() {
            __UcPagerVM.PageNum = 1;
            //LoadVoucherData(); This command is run inside __UcPagerVM Property Changed.
            base.Run_SearchCommand();
        }

        private ObservableCollection<Option> __compLineGrpLst;

        public ObservableCollection<Option> CompLineGrpLst {
            get { return this.__compLineGrpLst; }
            set {
                Set(() => CounterLst, ref __compLineGrpLst, value);
                RaisePropertyChanged("CompLineGrpLst");
            }
        }

        private ObservableCollection<Option> __voucherTypeLst;

        public ObservableCollection<Option> VoucherTypeLst {
            get { return this.__voucherTypeLst; }
            set {
                Set(() => VoucherTypeLst, ref __voucherTypeLst, value);
                RaisePropertyChanged("VoucherTypeLst");
            }
        }

        private bool _IsReturnBusy = false;

        public bool IsReturnBusy {
            get { return _IsReturnBusy; }
            set { Set(() => IsReturnBusy, ref _IsReturnBusy, value); }
        }

        #region Data Binding

        private ObservableCollection<GetVoucherResult> __VoucherData;

        public ObservableCollection<GetVoucherResult> VoucherData {
            get { return __VoucherData; }
            set { Set(() => VoucherData, ref __VoucherData, value); }
        }

        private List<GetVoucherResult> __voucherLstData;

        public List<GetVoucherResult> VoucherLstData {
            get { return __voucherLstData; }
            set { Set(() => VoucherLstData, ref __voucherLstData, value); }
        }

        private ICommand _isSelect;

        public ICommand isSelect {
            get {
                if (_isSelect == null) {
                    _isSelect = new RelayCommand<object>((param) => SelectedData(param));
                }
                return _isSelect;
            }
        }

        private void SelectedData(object pRecord) {
            IsAllSelected = VoucherData.Where(p => p.wIsSelected == true).ToList().Count == VoucherData.Count;
        }

        #endregion Data Binding

        private char CurrentLineGrp {
            get { return Convert.ToChar(string.IsNullOrEmpty(LoginInfo.wLineGrp) ? " " : LoginInfo.wLineGrp); }
        }

        #region Function

        private async void LoadVoucherData() {
            IsBusy = true;
            try {
                GetVoucher_ShareRp _u = await __repository.GetVoucherAsync(new GetVoucher_ShareRt {
                    pCounterRID = Convert.ToInt64(string.IsNullOrEmpty(__spvm.UcList1VM.Key) ? "0" : __spvm.UcList1VM.Key),
                    pCorpordateRID = 0,
                    pVoucherRefNo = 0,//Convert.ToInt64(string.IsNullOrEmpty(__spvm.wText1) ? "0" : __spvm.wText1),
                    pVoucherType = string.Empty,
                    pStatus = 'N',
                    bPageSize = __UcPagerVM.PageSize,
                    bPageNum = __UcPagerVM.PageNum,
                    bLangCd = LoginInfo.wUsrSysLang,
                    pFromVoucherRefNo = __spvm.UcIntRangeVM2.wFmInt == null ? 0 : __spvm.UcIntRangeVM2.wFmInt,
                    pToVoucherRefNo = __spvm.UcIntRangeVM2.wToInt == null ? 0 : __spvm.UcIntRangeVM2.wToInt,
                    bIp = LoginInfo.wCurrentIp
                });

                if (_u.msg == "OK") {
                    // remove temp used voucher list.
                    List<GetVoucherResult> _voucherList = _u.wLst.ToList();
                    List<string> usedVoucherNoList = new List<string>();
                    if (ParamIn.bData != null) {
                        usedVoucherNoList = (ParamIn.bData as List<string>);
                    }
                    foreach (string item in usedVoucherNoList) {
                        GetVoucherResult obj = _u.wLst.Where(x => x.wVoucherRefNo.ToString() == item).FirstOrDefault();
                        if (obj != null) {
                            _voucherList.Remove(obj);
                        }
                    }

                    if (_u.wRecordCount > 0) {
                        GetVoucherResult[] _lst = _voucherList.ToArray();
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
                            }
                        }
                        VoucherData = new ObservableCollection<GetVoucherResult>(_lst);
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

        #endregion Function

        #region UC

        private SearchPanelViewModel __spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__spvm == null) {
                    __spvm = new SearchPanelViewModel(this.FunctionCd);
                    __spvm.SearchPanelModel = new List<SearchPanelModel>();

                    LoadCounterData();

                    __spvm.SearchPanelModel.Add(
                        new SearchPanelModel {
                            pControl = SearchControl.UcList1,
                            pSeq = 1,
                            pVisibility = true,
                            pParentPanel = ParentPanel.NormalPanel,
                            pUcList_ItemListName = Lang.wSellingCounter,
                            pUcList_ItemList = CounterLst.ToList(),
                            pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                            pUcList_ShowType = UcListShowType.ComboBox,
                        });
                    __spvm.UcList1VM.wTextMinWidth = 160;
                    __spvm.SearchPanelModel.Add(
                      new SearchPanelModel {
                          pControl = SearchControl.UcIntRange2,
                          pSeq = 2,
                          pVisibility = true,
                          pParentPanel = ParentPanel.NormalPanel,
                          pUcIntRange_Text = Lang.wVoucher + " " + Lang.txtNumber,
                      });
                }
                return __spvm;
            }
        }

        #endregion UC

        #region UcPagerVM

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadVoucherData();
                    break;
            }
        }

        #endregion UcPagerVM

        private void LoadCounterData() {
            IsBusy = true;
            try {
                ObservableCollection<Option> list = new ObservableCollection<Option>();
                list.Add(new Option { Title = string.Empty, Key = "0" });
                if (SysInfo.mServiceCounter != null && SysInfo.mServiceCounter.Count > 0) {
                    foreach (mServiceCounterModel result in SysInfo.mServiceCounter)
                        list.Add(new Option { Title = result.wCode + '-' + result.wName, Key = result.RowID.ToString() });
                }

                CounterLst = list;
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private ICommand _selectAllCommand;

        public ICommand selectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand<object>((param) => SelectAllCommand(param));
                }
                return _selectAllCommand;
            }
        }

        private bool _isAllSelected;

        public bool IsAllSelected {
            get { return this._isAllSelected; }
            set {
                Set(() => IsAllSelected, ref _isAllSelected, value);
                RaisePropertyChanged("IsAllSelected");
            }
        }

        private void SelectAllCommand(object pRecord) {
            VoucherData = new ObservableCollection<GetVoucherResult>(VoucherData.Select(p => { p.wIsSelected = IsAllSelected; return p; }).ToList());
        }

        public override void Run_ResetCommand() {
            if (__spvm != null) {
                __spvm.Reset();
            }
            LoadVoucherData();
            base.Run_ResetCommand();
        }

        public override bool Before_SaveCommand() {
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            if (VoucherData != null && VoucherData.Count > 0)
                ParamIn.bData = VoucherData.Where(v => v.wIsSelected == true).ToList();
            else
                ParamIn.bData = null;
            ParamOut = ParamIn;
            Run_CloseCommand(true);
        }
    }
}