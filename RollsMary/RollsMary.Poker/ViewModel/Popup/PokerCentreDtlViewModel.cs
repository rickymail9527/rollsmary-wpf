using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Poker.ViewModel.Popup {
    public class PokerCentreDtlViewModel : ViewModelBase {

        //CleanUp Action
        public override void Cleanup() {
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerCentreDtlViewModel>(TypeKey);
        }

        #region properties
        private IPokerRepository _repository;
        private bool __ConfirmSave = false;
        #endregion

        #region public function
        public PokerCentreDtlViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POKERCENTREDTL;
            base.Set_ViewModel();
        }
        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override async void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success && pFunctionCd == ViewModelCode.POKERCENTRCONFIRM) {
                var rp = await _repository.SetPokerTranCentreApproval(new SetPokerTranCentreApprovalRt { pRowid = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, pStatus = "CONFIRM" });
                if (rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + rp.msg);
                }
            }

            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        #endregion

        #region getter and setter
        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseECHIPResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseECHIPResult {
            get { return _PokerTranCentreResponseECHIPResult; }
            set {
                Set(() => PokerTranCentreResponseECHIPResult, ref _PokerTranCentreResponseECHIPResult, value);
            }
        }

        private ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> _PokerTranCentreResponseEIOUResult;
        public ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult> PokerTranCentreResponseEIOUResult {
            get { return _PokerTranCentreResponseEIOUResult; }
            set {
                Set(() => PokerTranCentreResponseEIOUResult, ref _PokerTranCentreResponseEIOUResult, value);
            }
        }
        #endregion


        #region icommand
        private ICommand _addFinacialCentreCommand;
        public ICommand AddFinacialCentreCommand {
            get {
                if (_addFinacialCentreCommand == null) {
                    _addFinacialCentreCommand = new RelayCommand<object>((param) => OnAddFinacialCentre(param));
                }
                return _addFinacialCentreCommand;
            }
        }

        private ICommand _addMarkerCommand;
        public ICommand AddMarkerCommand {
            get {
                if (_addMarkerCommand == null) {
                    _addMarkerCommand = new RelayCommand<object>((param) => OnAddMarker(param));
                }
                return _addMarkerCommand;
            }
        }

        private GetPokerTranCentreRequestResult _pokerTranCentreRequestResult;
        public GetPokerTranCentreRequestResult PokerTranCentreRequestResult {
            get { return _pokerTranCentreRequestResult; }
            set {
                Set(() => PokerTranCentreRequestResult, ref _pokerTranCentreRequestResult, value);
            }
        }




        #endregion

        #region private function
        private void OnAddMarker(object param) {
            ModelBase _param = new ModelBase() {
                bFunctionCd = ViewModelCode.POKERCENTREDTL,
                bActionType = ActionType.INSERT,
                bAgentCodeIn = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCodeIn,
                bMsg = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode + ";" + ((GetPokerTranCentreRequestResult)ParamIn.bData).ReqIOUAmt.ToString(),
                bData = new ModelBase { bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, bType = "EIOU" }
            };
            CreatePopup("RollsMary.Marker.dll", "RollsMary.Marker.View.MarkerDtlV2View", "", _param, true, ActionType.INSERT);
            LoadData();
        }

        private void OnAddFinacialCentre(object param) {
            CreatePopup("RollsMary.Store.dll", "RollsMary.Store.View.FinancialCentreView", "",
                new FinancialCentreModel() {
                    bFunctionCd = ViewModelCode.POKERCENTREDTL,
                    bActionType = ActionType.INSERT,
                    pDisplayType = FinancialDisplayType.CHIP_B,
                    bAgentCodeIn = ((GetPokerTranCentreRequestResult)ParamIn.bData).AgentCodeIn,
                    wCurrCode = ((GetPokerTranCentreRequestResult)ParamIn.bData).CurrCode,
                    wAmount = ((GetPokerTranCentreRequestResult)ParamIn.bData).ReqChipBAmt.Value,
                    bData = new ModelBase { bRowID = ((GetPokerTranCentreRequestResult)ParamIn.bData).RowID.Value, bType = "ECHIP_B" }
                }, true, ActionType.INSERT);
            LoadData();
        }


        private async void LoadData() {
            PokerTranCentreRequestResult = (GetPokerTranCentreRequestResult)ParamIn.bData;
            IsBusy = true;
            try {
                GetPokerTranCentreResponse_ByRowIDRt _rt = new GetPokerTranCentreResponse_ByRowIDRt() { pPokerTranCentreRID = PokerTranCentreRequestResult.RowID.Value };
                GetPokerTranCentreResponse_ByRowIDRp _rp = await _repository.GetPokerTranCentreResponse_ByRowID(_rt);
                if (_rp.msg == "OK" || _rp.msg == null) {
                    if (_rp.wRecordCount > 0) {
                        PokerTranCentreResponseECHIPResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "ECHIP_B"));
                        PokerTranCentreResponseEIOUResult = new ObservableCollection<GetPokerTranCentreResponse_ByRowIDResult>(_rp.wLst.Where(w => w.RecType == "EIOU"));
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        private void SaveData() {

            //Popup確認 在ParamIn傳入實際出碼的數字
            CreatePopup(typeof(View.Popup.PopupPokerCentreConfirmView), ViewModelCode.POKERCENTRCONFIRM,
                new Model.PokerCentreConfirmModel() {
                    wCName = PokerTranCentreRequestResult.AgentCName,
                    wCurrCode = PokerTranCentreRequestResult.CurrCode,
                    wChipAmt = PokerTranCentreRequestResult.ChipAmt

                });
        }
        #endregion
    }

}
