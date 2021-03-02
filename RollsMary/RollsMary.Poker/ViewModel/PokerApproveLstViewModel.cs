using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Poker.View.Popup;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel {
    public class PokerApproveLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerApproveLstViewModel>(TypeKey);
        }

        #region private properties
        private IPokerRepository _repository;
        #endregion private properties

        #region Constructor
        public PokerApproveLstViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
        }
        #endregion

        #region getters and setters
        private ObservableCollection<GetPokerTranCentreRequestResult> _PokerTranCentreRequestPResult;
        public ObservableCollection<GetPokerTranCentreRequestResult> PokerTranCentreRequestPResult {
            get { return _PokerTranCentreRequestPResult; }
            set { Set(() => PokerTranCentreRequestPResult, ref _PokerTranCentreRequestPResult, value); }
        }

        private ObservableCollection<GetPokerTranCentreRequestResult> _PokerTranCentreRequestOResult;
        public ObservableCollection<GetPokerTranCentreRequestResult> PokerTranCentreRequestOResult {
            get { return _PokerTranCentreRequestOResult; }
            set { Set(() => PokerTranCentreRequestOResult, ref _PokerTranCentreRequestOResult, value); }
        }

        private string __HideColumns = "";
        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion

        #region Command

        private ICommand _RejectCommand;
        public ICommand RejectCommand {
            get {
                if (_RejectCommand == null) {
                    _RejectCommand = new RelayCommand<GetPokerTranCentreRequestResult>((param) => OnRejectData(param));
                }
                return _RejectCommand;
            }
        }

        private ICommand _ApproveCommand;
        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand<GetPokerTranCentreRequestResult>((param) => OnApproveData(param));
                }
                return _ApproveCommand;
            }
        }

        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<GetPokerTranCentreRequestResult>((param) => OnEditData(param));
                }
                return _EditCommand;
            }
        }

        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POKERAPPROVELST;
            ModuleTitle = Lang.typePOKERAPPROVELST_Core;
            TitleName = Lang.typePOKERAPPROVELST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Run_SearchCommand();
            //2019-04-24 確認出碼頁不需要返回按鈕
            SetCloseCommandEnable(false);
            //LoadData();
            base.Preload();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private function
        private async void LoadData() {
            IsBusy = true;
            try {
                GetPokerTranCentreRequestRt _rt = new GetPokerTranCentreRequestRt();
                _rt.pCompNo = LoginInfo.wCompNo;
                GetPokerTranCentreRequestRp _rp = await _repository.GetPokerTranCentreRequestAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        PokerTranCentreRequestPResult = new ObservableCollection<GetPokerTranCentreRequestResult>(_rp.wLst.Where(w => w.RecStatus == "P"));
                        PokerTranCentreRequestOResult = new ObservableCollection<GetPokerTranCentreRequestResult>(_rp.wLst.Where(w => w.RecStatus == "O"));
                    } else {
                        PokerTranCentreRequestPResult?.Clear();
                        PokerTranCentreRequestOResult?.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    PokerTranCentreRequestPResult?.Clear();
                    PokerTranCentreRequestOResult?.Clear();
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private void OnRejectData(GetPokerTranCentreRequestResult _Result) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFunctionCd = "Reject" }, ViewModelCode.POKERAPPROVELST);
        }

        private void OnApproveData(GetPokerTranCentreRequestResult _Result) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFunctionCd = "Approve" }, ViewModelCode.POKERAPPROVELST);
        }

        private void OnEditData(GetPokerTranCentreRequestResult _Result) {
            Check_ActionCodeProcess("EDIT", new ModelBase() { bData = _Result, bFunctionCd = "Edit" }, ViewModelCode.POKERAPPROVELST);
        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam.bFunctionCd == "Approve") {
                CreatePopup(typeof(PokerCentreDtlView), "", pParam, true, ActionType.EDIT);
            } else if (pParam.bFunctionCd == "Reject") {
                var rp = await _repository.SetPokerTranCentreApprovalAsync(new SetPokerTranCentreApprovalRt { pRowid = ((GetPokerTranCentreRequestResult)pParam.bData).RowID.Value, pStatus = "DENY" });
                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                }
            } else if (pParam.bFunctionCd == "Edit") {
                CreatePopup(typeof(PokerCentreDtlView), "", pParam, true, ActionType.EDIT);
            }
            LoadData();
        }


        #endregion
    }
}
