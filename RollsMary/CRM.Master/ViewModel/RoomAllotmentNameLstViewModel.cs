using CRM.Master.MasterService;
using CRM.Master.Service;
using CRM.Master.View;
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
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Master.ViewModel {
    public class RoomAllotmentNameLstViewModel : ViewModelBase {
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
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RoomAllotmentNameLstViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region PRIVATE FIELDS
        private IMasterRepository __repository;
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
                    __ucPagerVM = new UcPagerViewModel() { PageNum = 1, PageSize = 100 };
                    __ucPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }

                return __ucPagerVM;
            }
        }

        private ObservableCollection<GetRoomAllotment_MasterResult> __roomAllotmentLst;
        public ObservableCollection<GetRoomAllotment_MasterResult> RoomAllotmentLst {
            get { return __roomAllotmentLst ?? (__roomAllotmentLst = new ObservableCollection<GetRoomAllotment_MasterResult>()); }
            set { Set(() => RoomAllotmentLst, ref __roomAllotmentLst, value); }
        }

        private ObservableCollection<Option> __statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return __statusLst; }
            set { Set(() => StatusLst, ref __statusLst, value); }
        }
        #endregion

        #region ICOMMAND
        private ICommand __editRoomAllotmentCommand;
        public ICommand EditRoomAllotmentCommand {
            get { return __editRoomAllotmentCommand ?? (__editRoomAllotmentCommand = new RelayCommand<GetRoomAllotment_MasterResult>(EditRoomAllotment)); }
        }

        private ICommand __removeRoomAllotmentCommand;
        public ICommand RemoveRoomAllotmentCommand {
            get { return __removeRoomAllotmentCommand ?? (__removeRoomAllotmentCommand = new RelayCommand<GetRoomAllotment_MasterResult>(RemoveRoomAllotment)); }
        }
        #endregion

        #region CONSTRUCTOR
        public RoomAllotmentNameLstViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region OVERRIDE
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROOMALLOTMENTNAMELST;
            ModuleTitle = "ROOMALLOTMENTNAMELST";
            TitleName = Lang.typeROOMALLOTMENTNAMELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.DelCommand, false);
            Set_CommandEnable(CommandLst.SaveCommand, false);

            this.SearchStr = null;

            this.OnLoaded();
        }

        private void OnLoaded() {
            this.IsBusy = true;

            StatusLst = Helper.Utils.GetLookupList("COMMON_STATUS");

            this.SearchPanelVM = this.GetSearchPanelVM();
            this.SearchPanelVM.ShowShortSearchPanel();

            this.IsBusy = false;

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_AddCommand() {
            var _param = new ModelBase() {
                bData = RoomAllotmentLst,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.ROOMALLOTMENTNAMEDTL
            };
            CreatePopup(typeof(RoomAllotmentNameDtlView), string.Empty, _param, true, ActionType.UPDATE);

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();

            Run_Base_Command(CommandLst.SearchCommand);
        }

        public override void Run_SearchCommand() {
            SearchStr = SearchPanelVM.GetSearchStr();

            UcPagerVM.PageNum = 1;
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            OnDeleteRoomAllotment(pParam.bData as GetRoomAllotment_MasterResult);
        }
        #endregion

        #region PROPERTY CHANGE EVENTS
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

        #region ASYNC CALL
        private async Task LoadData() {
            try {
                var _rp = await Task.Run(() => this.LoadData(UcPagerVM.PageNum, UcPagerVM.PageSize));
                var list = this.LoadDataCallback(_rp);
                if (list?.Length > 0) {
                    RoomAllotmentLst = new ObservableCollection<GetRoomAllotment_MasterResult>(list);
                    UcPagerVM.RecordCount = list.First()?.wRecordCount ?? 0;

                    SearchPanelVM.ShowShortSearchPanel();
                } else {
                    RoomAllotmentLst?.Clear();
                    UcPagerVM.RecordCount = 0;
                }
            } catch (Exception e) {
                ShowMessage(DialogType.Error, Lang.global_msgError + e.Message);
            }
        }

        private GetRoomAllotmentRp LoadData(int pageNum, int pageSize) {
            var _rt = new GetRoomAllotmentRt() {
                pName = SearchPanelVM.wText1,
                pCode = SearchPanelVM.wText2,
                pStatus = SearchPanelVM.UcList1VM.Key.IsNull(""),
                bPageNum = UcPagerVM.PageNum,
                bPageSize = UcPagerVM.PageSize,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return __repository.GetRoomAllotment(_rt);
        }

        private GetRoomAllotment_MasterResult[] LoadDataCallback(GetRoomAllotmentRp _rp) {
            GetRoomAllotment_MasterResult[] _lst = null;

            if (_rp?.msg == "OK") {
                if (_rp.wLst?.Length > 0) {
                    _lst = _rp.wLst;

                    string _sort = UcPagerVM.SortParam ?? string.Empty;
                    if (!string.IsNullOrEmpty(_sort)) {
                        if (_sort.IndexOf("|wName_DESC|") == 0) {//wName
                            _lst = _lst.OrderByDescending(s => s.wName).ToArray();
                        } else if (_sort.IndexOf("|wCode_DESC|") == 0) {
                            _lst = _lst.OrderByDescending(s => s.wCode).ToArray();
                        } else if (_sort.IndexOf("|wRemarks_DESC|") == 0) {
                            _lst = _lst.OrderByDescending(s => s.wRemarks).ToArray();
                        } else if (_sort.IndexOf("|wSeqNo_DESC|") == 0) { //wSeqNo
                            _lst = _lst.OrderByDescending(s => s.wSeqNo).ToArray();
                        } else if (_sort.IndexOf("|wStatus_DESC|") == 0) {
                            _lst = _lst.OrderByDescending(s => s.wStatus).ToArray();
                        } else if (_sort.IndexOf("|wCreateDate|") == 0) {
                            _lst = _lst.OrderBy(s => s.wCrtDt).ToArray();
                        }
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

            return _lst;
        }
        #endregion

        #region Function
        private async void EditRoomAllotment(GetRoomAllotment_MasterResult result) {
            var _param = new ModelBase() {
                bRowID = result.RowID,
                bData = result,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.ROOMALLOTMENTNAMEDTL
            };
            CreatePopup(typeof(RoomAllotmentNameDtlView), string.Empty, _param, true, ActionType.UPDATE);

            this.IsBusy = true;
            await this.LoadData();
            this.IsBusy = false;
        }

        private void RemoveRoomAllotment(GetRoomAllotment_MasterResult result) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel).Equals(MessageBoxResult.OK)) {
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = result });
            }
        }

        private async void OnDeleteRoomAllotment(GetRoomAllotment_MasterResult result) {
            if (!this.IsBusy) {
                try {
                    // Check經手人，如果沒有，提示經手人錯誤
                    long _wUpdBy = base.UpdateUserRid.GetValueOrDefault(0);
                    if (_wUpdBy <= 0)
                        throw new ArgumentException(Lang.global_msgMissActionCode);

                    this.IsBusy = true;

                    var _rt = new ActionRoomAllotRt {
                        bActionType = 'D',
                        bNonceToken = Guid.NewGuid().ToString(),
                        bMainCompNo = LoginInfo.wCompMainNo,
                        bIp = LoginInfo.wCurrentIp
                    };
                    _rt.pResult = new ActionRoomAllotSubRt {
                        pRoomAllotmentResult = new SetRoomAllotmentResult {
                            RowID = result.RowID,
                            wCode = result.wCode,
                            wRemark = result.wRemarks,
                            wName = result.wName,
                            wSeqNo = result.wSeqNo,
                            wStatus = 'T',
                            wUpdDt = DateTime.Now,
                            wUpdBy = _wUpdBy
                        },
                        pServiceCounterAllotmentResult = new SetServiceCounterAllotmentResult[0]
                    };

                    var _rp = await Task.Run(() => __repository.ActionRoomAllotment(_rt, ActionType.DELETE));
                    if (_rp.msg != "OK") {
                        ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", "Room Allotment", ActionType.DELETE.ToString(), _rp.msg));
                    } else {
                        await this.LoadData();
                    }
                } catch (Exception e) {
                    ShowMessage(DialogType.Error, string.Format("{0} - {1}", "Room Allotment Delete", e.Message));
                } finally {
                    IsBusy = false;
                }
            }
        }

        public SearchPanelViewModel GetSearchPanelVM() {
            var _spvm = new SearchPanelViewModel(this.FunctionCd) {
                SearchPanelModel = new List<SearchPanelModel>()
            };

            _spvm.SearchPanelModel.Add(
                new SearchPanelModel {
                    pControl = SearchControl.Text1,
                    pSeq = 1,
                    pVisibility = true,
                    pParentPanel = ParentPanel.NormalPanel,
                    pText_Text = Lang.txtRoomAllotmentName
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
                    pControl = SearchControl.UcList1,
                    pUcList_ItemListName = Lang.wStatus,
                    pVisibility = true,
                    pSeq = 3,
                    pParentPanel = ParentPanel.NormalPanel,
                    pUcList_ItemList = StatusLst.ToList(),
                    pUcList_SelectionMode = System.Windows.Controls.SelectionMode.Single,
                    pUcList_ShowType = UcListShowType.ComboBox
                });

            return _spvm;
        }
        #endregion
    }
}