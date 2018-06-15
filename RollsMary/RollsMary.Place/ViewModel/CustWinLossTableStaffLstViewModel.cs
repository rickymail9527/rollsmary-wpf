using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    /// <summary>
    /// 枱號跟單員工管理
    /// </summary>
    public class CustWinLossTableStaffLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }
            _spvm.Cleanup();
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustWinLossTableStaffLstViewModel>(TypeKey);
        }

        private PlaceRepository _repository = new PlaceRepository();
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTWINLOSSTABLESTAFF;
            base.TitleName = Lang.typeCUSTWINLOSSTABLESTAFF_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
        }

        private ObservableCollection<GetCustWinLossTableStaffLstResult> _GetCustWinLossTableStaffLst;
        public ObservableCollection<GetCustWinLossTableStaffLstResult> GetCustWinLossTableStaffLst { get { return _GetCustWinLossTableStaffLst; } set { Set(() => GetCustWinLossTableStaffLst, ref _GetCustWinLossTableStaffLst, value); } }

        //Search Panel Binding
        private SearchPanelViewModel _spvm;

        public SearchPanelViewModel SearchPanelVM {
            get {
                if (_spvm == null) {
                    _spvm = new SearchPanelViewModel(this.FunctionCd);
                    _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
                    _spvm.SearchPanelModel.Add(new SearchPanelModel {
                        pControl = SearchControl.Company,
                        pSeq = 1,
                        pVisibility = true,
                        pParentPanel = ParentPanel.NormalPanel,
                        pCompIsShowAllLocation = false,
                        pCompIsShowCurrCode = false
                    });
                }
                return _spvm;
            }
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

        //Command Function
        //Just override the command which you use.

        //Grid Command
        private ICommand _editGrid;
        public ICommand editGrid {
            get {
                if (_editGrid == null) {
                    _editGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _editGrid;
            }
        }

        #region public function
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {

            if (pParam != null && pParam.bData != null && pParam.bData is GetCustWinLossTableStaffLstResult) {
                GetCustWinLossTableStaffLstResult _result = (GetCustWinLossTableStaffLstResult)pParam.bData;
                SaveData(_result);
            }
        }

        public override void Run_ResetCommand() {
            if (_spvm != null) {
                _spvm.Reset();
            }
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = _spvm.GetSearchStr();

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = _spvm.GetSearchStr();
            _UcPagerVM.PageNum = 1;
            base.Run_SearchCommand();
        }


        #endregion

        #region private Function

        private async void LoadData() {
            IsBusy = true;
            try {
                GetCustWinLossTableStaffLstRp _u = await _repository.GetCustWinLossTableStaffLstAsync(new GetCustWinLossTableStaffLstRt() {
                    pCompNo = _spvm.UcCompanyVM.wCompNo,
                    pCageCodeIn = _spvm.UcCompanyVM.wCageCodeIn,
                    pStatus = 'O',
                    bMainCompNo = LoginInfo.wCompNo,
                    pPageNum = _UcPagerVM.PageNum,
                    pPageSize = _UcPagerVM.PageSize
                });

                if (_u.wRecordCount > 0) {
                    GetCustWinLossTableStaffLst = new ObservableCollection<GetCustWinLossTableStaffLstResult>(_u.wLst);
                    _UcPagerVM.RecordCount = GetCustWinLossTableStaffLst.Select(s => s.wCnt).FirstOrDefault() ?? 0;
                    if (_spvm != null) {
                        _spvm.ShowShortSearchPanel();
                    }
                } else {
                    if (GetCustWinLossTableStaffLst != null)
                        GetCustWinLossTableStaffLst.Clear();
                    _UcPagerVM.RecordCount = 0;
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bRowID = ((GetCustWinLossTableStaffLstResult)pRecord).RowID, bData = (GetCustWinLossTableStaffLstResult)pRecord, bActionType = ActionType.EDIT });
        }

        private async void SaveData(GetCustWinLossTableStaffLstResult model) {
            GetCustWinLossTableStaffModel _pModel = new GetCustWinLossTableStaffModel() {
                RowID = model.RowID,
                wStatus = 'C',
                wTableRID = model.wTableRID,
                wAuthBy = base.UpdateUserRid ?? 0,
                wFollowBy = model.wFollowBy,
            };

            SetCustWinLossTableStaffRt _rt = new SetCustWinLossTableStaffRt() {
                _pLst = new GetCustWinLossTableStaffModel[] { _pModel },
                bActionType = 'D'
            };

            SetCustWinLossTableStaffRp _rp = await _repository.SetCustWinLossTableStaff(_rt);
            if (_rp.msg == "OK") {
                _repository.SetQuickTranRequestWithLoginUsrAsync(new SetQuickTranRequestWithLoginUsrRt {
                    pCompNo = LoginInfo.wCompNo,
                    bActionType = 'I',
                    pUsrRIDLst = new long[] { LoginInfo.wUserRid ?? 0 },
                    pDeviceUID = "",
                    bMainCompNo = LoginInfo.wCompMainNo
                });
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
                SetQuickTranRequest();
            } else {
                ShowMessage(DialogType.Information, Lang.global_msgError + "\n" + _rp.msg);

            }

        }

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    if (SearchStr_Org != _spvm.GetSearchStr()) {
                        Run_Base_Command(CommandLst.SearchCommand);
                    } else {
                        LoadData();
                    }
                    break;
            }
        }

        private async void SetQuickTranRequest() {
            try {
                SetQuickTranRequestWithLoginUsrRt _rt = new SetQuickTranRequestWithLoginUsrRt() { pCompNo = LoginInfo.wCompNo, pUsrRIDLst = new long[] { this.UpdateUserRid ?? 0 }, bActionType = 'I', bMainCompNo = LoginInfo.wCompMainNo };
                SetQuickTranRequestWithLoginUsrRp _rp = await _repository.SetQuickTranRequestWithLoginUsrAsync(_rt);

            } finally {

            }
        }
        #endregion


    }
}