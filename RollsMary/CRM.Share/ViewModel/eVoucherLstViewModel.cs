using CRM.Share.Service;
using CRM.Share.ShareService;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows.Input;

namespace CRM.Share.ViewModel {
    public class eVoucherLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }
            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<eVoucherLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region FIELDS
        private IShareRepository __repository;
        private List<string> __usedVoucherNoLst; //已被訂單使用的消費券
        #endregion

        #region PROPERTY
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd) {
                        SearchPanelModel = new List<SearchPanelModel>()
                    };
                    __searchPanelVM.ShowShortSearchPanel();
                }

                return __searchPanelVM;
            }
            private set { Set(() => SearchPanelVM, ref __searchPanelVM, value); }
        }

        private UcPagerViewModel __ucPagerVM;
        public UcPagerViewModel UcPagerVM {
            get {
                if (__ucPagerVM == null) {
                    __ucPagerVM = new UcPagerViewModel { PageSize = 20, PageNum = 1 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<Option> __serviceCounterLst;
        public ObservableCollection<Option> ServiceCounterLst {
            get { return __serviceCounterLst; }
            set { Set(() => ServiceCounterLst, ref __serviceCounterLst, value); }
        }

        private ObservableCollection<GetVoucherResult> __voucherLst;
        public ObservableCollection<GetVoucherResult> VoucherLst {
            get { return __voucherLst ?? (__voucherLst = new ObservableCollection<GetVoucherResult>()); }
            set { Set(() => VoucherLst, ref __voucherLst, value); }
        }

        private bool __isSelectedAll;
        public bool IsSelectedAll {
            get { return __isSelectedAll; }
            set { Set(() => IsSelectedAll, ref __isSelectedAll, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __selectCommand;
        public ICommand SelectCommand {
            get { return __selectCommand ?? (__selectCommand = new RelayCommand<object>(SelectedChanged)); }
        }

        private ICommand __selectAllCommand;
        public ICommand SelectAllCommand {
            get { return __selectAllCommand ?? (__selectAllCommand = new RelayCommand<bool>(SelectAll)); }
        }
        #endregion

        #region CONSTUCTOR
        public eVoucherLstViewModel(IShareRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.UCVOUCHERLST;
            ModuleTitle = "UCVOUCHERLST";
            TitleName = Lang.typeUCVOUCHERLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            this.__usedVoucherNoLst = ParamIn.bData as List<string>;
            // 清空已使用過的消費券，Save通過些值回傳到訂單
            ParamIn.bData = null;

            await this.LoadDropDownData();
            this.SearchPanelVM.ShowShortSearchPanel();
            // 默認選中登錄的服務櫃檯
            this.SearchPanelVM.UcList1VM.SelectedValue = LoginInfo.wServiceCounterRid.ToString();

            await this.LoadVoucherData();

            base.Preload();

            this.IsBusy = false;
        }

        public override async void Run_ResetCommand() {
            SearchPanelVM.Reset();

            this.IsBusy = true;
            await this.LoadVoucherData();
            this.IsBusy = false;
        }

        public override void Run_SearchCommand() {
            UcPagerVM.PageNum = 1;
        }

        public override void Run_SaveCommand() {
            ParamIn.bData = VoucherLst?.Where(item => item.wIsSelected == true).ToList();

            ParamOut = ParamIn;
            Run_CloseCommand(true);
        }
        #endregion

        #region PROPERTY CHANGED
        private async void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    this.IsBusy = true;
                    await this.LoadVoucherData();
                    this.IsBusy = false;
                    break;
            }
        }
        #endregion

        #region Load Data
        private async Task LoadDropDownData() {
            ObservableCollection<Option> _serviceCounterLst = null;

            _serviceCounterLst = await Task.Factory.StartNew(() => LoadServiceCounter());

            ServiceCounterLst = _serviceCounterLst;

            this.SearchPanelVM = this.GetSearchPanelVM();
        }

        private ObservableCollection<Option> LoadServiceCounter() {
            var _list = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = "0" } };
            _list.AddRange(SysInfo.mServiceCounter?.Select(result => new Option { Title = result.wCode + '-' + result.wName, Key = result.RowID.ToString() }));

            return _list;
        }

        private async Task LoadVoucherData() {
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadVoucherData(UcPagerVM.PageSize, UcPagerVM.PageNum));
                var list = this.LoadVoucherDataCallback(_rp);
                if (list?.Length > 0) {
                    VoucherLst = new ObservableCollection<GetVoucherResult>(list);
                    UcPagerVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    VoucherLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetVoucher_ShareRp LoadVoucherData(int pPageSize, int pPageNum) {
            var _rt = new GetVoucher_ShareRt {
                pCounterRID = SearchPanelVM.UcList1VM.Key.TryParse<long>(),
                pCorpordateRID = 0,
                pVoucherRefNo = 0,
                pVoucherType = string.Empty,
                pStatus = 'N',
                bPageSize = pPageSize,
                bPageNum = pPageNum,
                bLangCd = LoginInfo.wUsrSysLang,
                pFromVoucherRefNo = SearchPanelVM.UcIntRangeVM2.wFmInt ?? 0,
                pToVoucherRefNo = SearchPanelVM.UcIntRangeVM2.wToInt ?? 0,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetVoucher(_rt);
        }

        private GetVoucherResult[] LoadVoucherDataCallback(GetVoucher_ShareRp _rp) {
            GetVoucherResult[] list = null;

            if (_rp != null) {
                if (_rp.msg == "OK") {
                    // 不顯示已被使用的消費券
                    var _voucherLst = _rp.wLst.ToList();
                    if (__usedVoucherNoLst?.Count > 0) {
                        foreach (string item in __usedVoucherNoLst) {
                            var _voucher = _voucherLst.FirstOrDefault(x => x.wVoucherRefNo.ToString() == item);
                            if (_voucher != null)
                                _voucherLst.Remove(_voucher);
                        }
                    }

                    if (_rp.wLst?.Length > 0) {
                        list = _voucherLst.ToArray();

                        string _sort = UcPagerVM.SortParam ?? "";
                        if (!string.IsNullOrEmpty(_sort)) {
                            if (_sort.IndexOf("|wSellingCounter_DESC|") == 0) {//wCounterCName
                                list = list.OrderByDescending(s => s.wCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wSellingCounter|") == 0) {
                                list = list.OrderBy(s => s.wCounterCName).ToArray();
                            } else if (_sort.IndexOf("|wLineGrp_DESC|") == 0) {//wCorporateCName
                                list = list.OrderByDescending(s => s.wCorporateCName).ToArray();
                            } else if (_sort.IndexOf("|wLineGrp|") == 0) {
                                list = list.OrderBy(s => s.wCorporateCName).ToArray();
                            } else if (_sort.IndexOf("|txtNumber_DESC|") == 0) { //wVoucherRefNo
                                list = list.OrderByDescending(s => s.wVoucherRefNo).ToArray();
                            } else if (_sort.IndexOf("|txtNumber|") == 0) {
                                list = list.OrderBy(s => s.wVoucherRefNo).ToArray();
                            } else if (_sort.IndexOf("|wType_DESC|") == 0) { //wVoucherType
                                list = list.OrderByDescending(s => s.wVoucherType).ToArray();
                            } else if (_sort.IndexOf("|wType|") == 0) {
                                list = list.OrderBy(s => s.wVoucherType).ToArray();
                            } else if (_sort.IndexOf("|wValue_DESC|") == 0) { //wVoucherValueStr
                                list = list.OrderByDescending(s => s.wVoucherValueStr).ToArray();
                            } else if (_sort.IndexOf("|wValue|") == 0) {
                                list = list.OrderBy(s => s.wVoucherValueStr).ToArray();
                            } else if (_sort.IndexOf("|wRemark_DESC|") == 0) { //wRemark
                                list = list.OrderByDescending(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wRemark|") == 0) {
                                list = list.OrderBy(s => s.wRemark).ToArray();
                            } else if (_sort.IndexOf("|wStatus_DESC|") == 0) { //wStatus
                                list = list.OrderByDescending(s => s.wVoucherStatus).ToArray();
                            } else if (_sort.IndexOf("wStatus|") == 0) {
                                list = list.OrderBy(s => s.wVoucherStatus).ToArray();
                            }
                        }
                    } else {
                        ShowMessage(DialogType.Information, string.Format("{1} - {0}", Lang.wVoucher, Lang.global_msgNoRecord));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }

            return list;
        }
        #endregion

        #region PRIVATE FUNCTION
        private void SelectedChanged(object pRecord) {
            IsSelectedAll = VoucherLst.Count(x => x.wIsSelected == true) == VoucherLst.Count;
        }

        private void SelectAll(bool pIsSelectAll) {
            VoucherLst.Foreach(item => item.wIsSelected = pIsSelectAll);
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.UcList1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemListName = Lang.wSellingCounter,
                    pUcList_ItemList = ServiceCounterLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox,
                });
            _spvm.UcList1VM.wTextMinWidth = 160;
            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcIntRange2,
                  pSeq = 2,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcIntRange_Text = Lang.wVoucher + " " + Lang.txtNumber,
              });

            return _spvm;
        }
        #endregion
    }
}