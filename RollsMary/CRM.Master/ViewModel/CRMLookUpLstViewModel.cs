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
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class CRMLookUpLstViewModel : ViewModelBase {
        #region CLEANUP
        public override void Cleanup() {
            if (__ucPagerVM != null) {
                __ucPagerVM.PropertyChanged -= UcPagerVM_PropertyChanged;
                __ucPagerVM.Cleanup();
            }

            if (__searchPanelVM != null) {
                __searchPanelVM.Cleanup();
            }

            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CRMLookUpLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE VARIABLES
        private IMasterRepository __repository;

        private string __type = "";
        private string __code = "";
        private string __title = "";
        private string __status = "";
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
                    __ucPagerVM = new UcPagerViewModel { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetLookUpLstResult> __lookUpLst;
        public ObservableCollection<GetLookUpLstResult> LookUpLst {
            get { return __lookUpLst; }
            set { Set(() => LookUpLst, ref __lookUpLst, value); }
        }

        private ObservableCollection<Option> __lookupTypeLst;
        public ObservableCollection<Option> LookupTypeLst {
            get { return __lookupTypeLst; }
            set { Set(() => LookupTypeLst, ref __lookupTypeLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editCommand;
        public ICommand EditCommand {
            get { return __editCommand ?? (__editCommand = new RelayCommand<GetLookUpLstResult>(Edit)); }
        }

        private ICommand __removeCommand;
        public ICommand RemoveCommand {
            get { return __removeCommand ?? (__removeCommand = new RelayCommand<GetLookUpLstResult>(Remove)); }
        }
        #endregion

        #region CONSTRUCTOR
        public CRMLookUpLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.CRMLOOKUPLST;
            ModuleTitle = "CRMLOOKUPLST";
            TitleName = Lang.typeCRMLOOKUPLST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private async void OnLoaded() {
            this.IsBusy = true;

            await this.LoadSearchPanelData();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bData = LookUpLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.CRMLOOKUPDTL
            };
            CreatePopup(typeof(CRMLookUpDtlView), string.Empty, _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            __type = SearchPanelVM.UcList1VM.Key;
            __code = SearchPanelVM.wText2;
            __title = SearchPanelVM.wText3;
            __status = SearchPanelVM.UcList2VM.Key;

            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteLookUp(pParam.bData as GetLookUpLstResult);
        }
        #endregion

        #region PROPERTY CHANGE EVENT
        private async void UcPagerVM_PropertyChanged(object sender, PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    // 翻頁時，如果搜索條件有改變，必須要輸入行動碼才能Load數據
                    if (SearchStr != SearchPanelVM.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        this.IsBusy = true;
                        await this.LoadData();
                        this.IsBusy = false;
                    }
                    break;
            }
        }
        #endregion

        #region ASYNC CALLS
        private async Task LoadSearchPanelData() {
            try {
                ObservableCollection<Option> _lookupTypeLst = null;
                ObservableCollection<Option> _statusLst = null;

                await Task.Run(() => {
                    Parallel.Invoke(
                        () => Thread.Sleep(500), // 此處要加個延時，否則線程切換會導致界面卡比較長時間
                        () => _lookupTypeLst = this.GetLookupTypeLst(),
                        () => _statusLst = LookupLst.Get("COMMON_STATUS")
                    );
                });

                LookupTypeLst = _lookupTypeLst;
                StatusLst = _statusLst;

                this.SearchPanelVM = this.GetSearchPanelVM();
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private ObservableCollection<Option> GetLookupTypeLst() {
            var _rt = new GetLookUpTypeRt { pStatus = ' ' };
            var _rp = __repository.GetLookUpType(_rt);

            var _lst = new ObservableCollection<Option> { new Option { Title = string.Empty, Key = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wType, Key = item.wType }));

            return _lst;
        }

        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    LookUpLst = new ObservableCollection<GetLookUpLstResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    LookUpLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetLookUpLstRp LoadData(int pPageNum, int pPageSize) {
            var _rt = new GetLookUpLstRt() {
                pType = __type.IsNull(string.Empty),
                pCode = __code.IsNull(string.Empty),
                pTitle = __title.IsNull(string.Empty),
                pStatus = __status.IsNull(" ")[0],
                bPageNum = pPageNum,
                bPageSize = pPageSize,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetLookUpLst(_rt);
        }

        private GetLookUpLstResult[] LoadDataCallback(GetLookUpLstRp _rp) {
            var _lst = default(GetLookUpLstResult[]);

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wType_DESC|") == 0) {//wCode
                            _lst = _lst.OrderByDescending(s => s.wType).ToArray();
                        } else if (_sort.IndexOf("|wType|") == 0) {
                            _lst = _lst.OrderBy(s => s.wType).ToArray();
                        } else if (_sort.IndexOf("|wCode_DESC|") == 0) {//wName
                            _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wParentCode_DESC|") == 0) { //wExpenseCategory
                            _lst = _lst.OrderByDescending(s => s.wParentCode).ToArray();
                        } else if (_sort.IndexOf("|wParentCode|") == 0) {
                            _lst = _lst.OrderBy(s => s.wParentCode).ToArray();
                        } else if (_sort.IndexOf("|wLangCd_DESC|") == 0) {//wGiftType
                            _lst = _lst.OrderByDescending(s => s.wLangCd).ToArray();
                        } else if (_sort.IndexOf("|wLangCd|") == 0) {
                            _lst = _lst.OrderBy(s => s.wLangCd).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wGiftSubtype
                            _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo|") == 0) {
                            _lst = _lst.OrderBy(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wTitle_DESC|") == 0) { //wStatus
                            _lst = _lst.OrderByDescending(s => s.wTitle).ToArray();
                        } else if (_sort.IndexOf("|wTitle|") == 0) {
                            _lst = _lst.OrderBy(s => s.wTitle).ToArray();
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
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null) {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            }

            return _lst;
        }
        #endregion

        #region Function
        private async void Edit(GetLookUpLstResult result) {
            var _param = new ModelBase() {
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.CRMLOOKUPDTL
            };
            CreatePopup(typeof(CRMLookUpDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void Remove(GetLookUpLstResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteLookUp(GetLookUpLstResult result) {
            try {
                // Check經手人，如果沒有，提示經手人錯誤
                long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                if (_wUpdBy <= 0) {
                    throw new ArgumentException(Lang.global_msgMissActionCode);
                } else {
                    this.IsBusy = true;

                    var _rt = new SetLookUpRt {
                        bActionType = 'D',
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pLst = new[]{
                        new SetLookUpResult {
                            //RowID = result.RowID,
                            wCode = result.wCode,
                            wParentCode = result.wParentCode,
                            wLangCd = result.wLangCd,
                            wTitle = result.wTitle,
                            wDescr = result.wDescr,
                            wType = result.wType,
                            wCanEdit = result.wCanEdit,
                            wCanSelect = result.wCanSelect,
                            wSeqNo = result.wSeqNo,
                            wStatus = 'T',
                            wUpdBy = _wUpdBy
                        }
                    };

                    var _rp = await Task.Run(() => __repository.SetLookUp(_rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} - {1}", "LookUp Delete", _rp.msg));
                    } else {
                        await this.LoadData();
                    }
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, string.Format("{0} - {1}", "LookUp Delete", e.Message));
            } finally {
                IsBusy = false;
            }
        }

        private SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList1,
                  pUcList_ItemListName = Lang.wType,
                  pVisibility = true,
                  pSeq = 1,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemList = LookupTypeLst.ToList(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox
              });

            _spvm.SearchPanelModel.Add(
             new SearchPanelModel {
                 pControl = SearchControl.Text2,
                 pSeq = 2,
                 pVisibility = true,
                 pParentPanel = ParentPanel.NormalPanel,
                 pText_Text = Lang.wCode

             });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.Text3,
                  pSeq = 3,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pText_Text = Lang.wTitle

              });

            _spvm.SearchPanelModel.Add(
              new SearchPanelModel {
                  pControl = SearchControl.UcList2,
                  pSeq = 4,
                  pVisibility = true,
                  pParentPanel = ParentPanel.NormalPanel,
                  pUcList_ItemListName = Lang.wStatus,
                  pUcList_ItemList = StatusLst.ToList(),
                  pUcList_SelectionMode = SelectionMode.Single,
                  pUcList_ShowType = UcListShowType.ComboBox

              });

            return _spvm;
        }
        #endregion
    }
}