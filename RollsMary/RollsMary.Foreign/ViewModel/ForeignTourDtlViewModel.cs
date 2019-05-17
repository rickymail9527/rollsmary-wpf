using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Foreign.ForeignService;
using RollsMary.Foreign.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Foreign.ViewModel {
    public class ForeignTourDtlViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ForeignTourDtlViewModel>(TypeKey);
        }

        #region properties

        private IForeignRepository __repository;
        private ActionType __PageType;
        private long __rowid;
        private long __pRowId;

        #endregion

        public ForeignTourDtlViewModel() {
            __repository = new ForeignRepository();
        }

        #region getter and setter

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.wAgentCodeText = Lang.global_txtAgent;
                    _UcAgentVM.wIsEnabled = false;
                }
                return _UcAgentVM;
            }
        }

        private UcCustomerViewModel _UcCustomerVM;
        public UcCustomerViewModel UcCustomerVM {
            get {
                if (_UcCustomerVM == null) {
                    _UcCustomerVM = new UcCustomerViewModel();
                }
                return _UcCustomerVM;
            }
        }

        private Visibility _VisCustCName = Visibility.Visible;
        public Visibility VisCustCName { get { return _VisCustCName; } set { Set(() => VisCustCName, ref _VisCustCName, value); } }

        private Visibility _VisCustExtName = Visibility.Visible;
        public Visibility VisCustExtName { get { return _VisCustExtName; } set { Set(() => VisCustExtName, ref _VisCustExtName, value); } }

        private Visibility _VisForeignCustExtID = Visibility.Visible;
        public Visibility VisForeignCustExtID { get { return _VisForeignCustExtID; } set { Set(() => VisForeignCustExtID, ref _VisForeignCustExtID, value); } }

        private GetForeignTourDtlByRIDResult _ForeignTourDtl;
        public GetForeignTourDtlByRIDResult ForeignTourDtl { get { return _ForeignTourDtl; } set { Set(() => ForeignTourDtl, ref _ForeignTourDtl, value); } }

        private ObservableCollection<GetForeignTourDtlByTourRIDResult> _ForeignTourDtlLst;
        public ObservableCollection<GetForeignTourDtlByTourRIDResult> ForeignTourDtlLst { get { return _ForeignTourDtlLst; } set { Set(() => ForeignTourDtlLst, ref _ForeignTourDtlLst, value); } }

        #endregion

        #region public functions

        public override void Preload() {
            if (ParamIn != null) {
                __rowid = ParamIn.bRowID;
                __pRowId = Convert.ToInt64(ParamIn.bData);
                __PageType = ParamIn.bActionType;
            }
            Set_CommandEnable(CommandLst.DelCommand, __PageType == ActionType.EDIT);
            LoadData();
            base.Preload();
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.FOREIGNTOURDTL;
            base.TitleName = Lang.txtForeignTourDtl;
            ModuleTitle = Lang.txtForeignTourDtl;
            base.Set_ViewModel();
        }

        public override bool Before_SaveCommand() {
            int _checkMember = 0;
            _checkMember = ForeignTourDtlLst.Where(q => (q.wCustomerRid == ForeignTourDtl.wCustomerRid && q.wCustomerRid != 0) ||
                                                                                                (q.wCustExtID == ForeignTourDtl.wCustExtID && q.wCustExtID != "")).Count();
            if (_checkMember > 0 && __PageType == ActionType.INSERT) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoRecExisted);
                return false;
            } else if ((ForeignTourDtl.wTourType == "LOCAL" && (UcAgentVM.wAgentCodeIn == null)) || string.IsNullOrEmpty(UcCustomerVM.wCustCName) || ForeignTourDtl.wCapitalAmt == 0
                  || ForeignTourDtl.wCapitalAmt == null || (String.IsNullOrEmpty(ForeignTourDtl.wCapitalType))) {
                ShowMessage(DialogType.Information, Lang.txtMsgInfoInputMissing);
                return false;
            }

            ForeignTourDtl.wCustomerRid = UcCustomerVM.wCustomerRID;
            ForeignTourDtl.wCustCName = UcCustomerVM.wCustCName;
            return true;
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_DelCommand() {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                return true;
            }
            return false;
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_DelCommand();
        }

        #endregion

        #region private functions

        private async void LoadData() {
            try {
                IsBusy = true;
                //加載列表信息
                GetByRowIdRt _rtLst = new GetByRowIdRt() { RowID = __pRowId, bPageNum = 1, bPageSize = Int32.MaxValue };
                GetForeignTourDtlByTourRIDRp _rpLst = await __repository.GetForeignTourDtlByTourRID(_rtLst);
                if (_rpLst.msg == "OK" && _rpLst.wRecordCount > 0) {
                    ForeignTourDtlLst = new ObservableCollection<GetForeignTourDtlByTourRIDResult>(_rpLst.wLst);
                } else {
                    ForeignTourDtlLst = new ObservableCollection<GetForeignTourDtlByTourRIDResult>();
                }

                if (__PageType == ActionType.EDIT) {
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __rowid };
                    GetForeignTourDtlByRIDRp _rp = await __repository.GetForeignTourDtlByRID(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        ForeignTourDtl = _rp.wLst.FirstOrDefault();
                    }
                    if (ForeignTourDtl.wCustomerRid == 0) {
                        UcCustomerVM.wIsEnabled = false;
                    } else {
                        VisForeignCustExtID = Visibility.Visible;
                        VisCustExtName = Visibility.Visible;
                    }
                } else {
                    //根據RowID獲取mForeignTour中的相關信息
                    GetForeignTourByRowIdResult _temp = new GetForeignTourByRowIdResult();
                    GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __pRowId };
                    GetForeignTourByRowIdRp _rp = await __repository.GetForeignTourByRowId(_rt);
                    if (_rp.msg == "OK" && _rp.wRecordCount > 0) {
                        _temp = _rp.wLst.FirstOrDefault();
                    }
                    ForeignTourDtl = new GetForeignTourDtlByRIDResult() {
                        wTourType = _temp.wTourType,
                        wForeignTourNo = _temp.wForeignTourNo,
                        wForeignTourRID = _temp.RowID,
                        wAgentCodeIn = _temp.wAgentCodeIn,
                        wCageCodeIn = _temp.wCageCodeIn,
                        wCompNo = _temp.wCompNo,
                        wStatus = 'O',
                        wCustExtID = "",
                        wCustExtName = ""
                    };
                    VisForeignCustExtID = Visibility.Collapsed;
                    VisCustExtName = Visibility.Collapsed;
                }

                _UcAgentVM.wAgentCodeIn = ForeignTourDtl.wAgentCodeIn;
                UcCustomerVM.wAgentCodeIn = ForeignTourDtl.wAgentCodeIn;
                UcCustomerVM.wCustCName = ForeignTourDtl.wCustCName;

                if (ForeignTourDtl.wCustomerRid != 0 && ForeignTourDtl.wCustomerRid != null) {
                    VisForeignCustExtID = Visibility.Collapsed;
                    VisCustExtName = Visibility.Collapsed;
                } else if (ForeignTourDtl.wCustExtID != "" && ForeignTourDtl.wCustExtID != null) {
                    VisCustCName = Visibility.Collapsed;
                    VisCustExtName = Visibility.Visible;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void DeleteData() {
            List<GetForeignTourDtlByRIDResult> _temp = new List<GetForeignTourDtlByRIDResult>();
            _temp.Add(ForeignTourDtl);
            SetForeignTourDtlRt _rt = new SetForeignTourDtlRt() {
                pData = _temp.ToArray(),
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompNo
            };
            SetBaseRp _rp = await __repository.SetForeignTourDtl(_rt);
            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgDelFail + "\n" + _rp.msg);
            }
        }

        private async void SaveData() {
            if (ForeignTourDtl.wStatus == 'C')
                ForeignTourDtl.wTerminatedDateTime = DateTime.UtcNow.AddHours(8);
            else if (ForeignTourDtl.wStatus == 'O')
                ForeignTourDtl.wTerminatedDateTime = null;

            ForeignTourDtl.wUpdBy = base.UpdateUserRid ?? 0;
            ForeignTourDtl.wUpdDt = DateTime.UtcNow.AddHours(8);
            List<GetForeignTourDtlByRIDResult> _temp = new List<GetForeignTourDtlByRIDResult>();
            _temp.Add(ForeignTourDtl);
            SetForeignTourDtlRt _rt = new SetForeignTourDtlRt() {
                pData = _temp.ToArray(),
                bActionType = __PageType == ActionType.INSERT ? 'I' : 'U',
                bMainCompNo = LoginInfo.wCompNo
            };


            SetBaseRp _rp = await __repository.SetForeignTourDtl(_rt);
            if (_rp.msg == "OK") {

                //保存圖片
                if (UcCustomerVM.UcPhotoVM.NewPhoto) {
                    Save_Image(_rp.ReturnRowID.ToString());
                }
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
            }
        }

        //上傳證件
        private void Save_Image(string pCustomerRID) {
            if (UcCustomerVM.UcPhotoVM.SaveFile(pCustomerRID, base.UpdateUserRid ?? 0)) {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand(PopupResultType.Success);
            }
        }
        #endregion
    }
}
