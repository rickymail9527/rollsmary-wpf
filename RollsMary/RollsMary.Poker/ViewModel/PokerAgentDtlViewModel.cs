using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Input;
namespace RollsMary.Poker.ViewModel {

    public class PokerAgentDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerAgentDtlViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerAgentDtlViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERAGENTDTL;
            SetDtlTitleName(Lang.typePOKERAGENTDTL_Core);
            ModuleTitle = Lang.typePOKERAGENTDTL_Core;
            this.TitleName = Lang.typePOKERAGENTDTL_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            if (ParamIn != null) {
                Set_CommandEnable(CommandLst.AddCommand, false, false);
                switch (ParamIn.bActionType) {
                    case ActionType.EDIT:
                        wTitleName = Lang.txtPokerAgentInfoEdit;
                        PokerAgentData = ParamIn.bData as GetPokerAgentResult;
                        if (PokerAgentData != null) {
                            UcAgentVM.wAgentCodeIn = PokerAgentData.AgentCodeIn;
                            wIsActivatePoker = PokerAgentData.IsActivatePoker == Convert.ToChar("Y") ? "Y" : "N";
                            wIsInsurePoker = PokerAgentData.IsInsurePoker == Convert.ToChar("Y") ? true : false;
                            wIsExcludePokerComm = PokerAgentData.ExcludePokerComm == Convert.ToChar("Y") ? true : false;
                            wIsPokerMNotic = PokerAgentData.IsPokerMNotic == Convert.ToChar("Y") ? true : false;
                            wIsPokerShowWinPercent = PokerAgentData.PokerShowWinPercent == Convert.ToChar("Y") ? true : false;
                        }

                        LoadData();

                        IsNew = false;
                        break;
                    case ActionType.INSERT:
                        wTitleName = Lang.txtPokerAgentNewAdd;
                        IsNew = true;

                        break;
                }
                //  Run_Base_Command(CommandLst.SearchCommand);
                base.Preload();
            }
        }


        #region private
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData();
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }

        private GetPokerAgentResult __PokerAgentData = new GetPokerAgentResult();
        public GetPokerAgentResult PokerAgentData {
            get { return __PokerAgentData; }
            set {
                Set(() => PokerAgentData, ref __PokerAgentData, value);
            }
        }


        private string _wTitleName = string.Empty;
        public string wTitleName {

            get { return _wTitleName; }
            set {
                Set(() => wTitleName, ref _wTitleName, value);
            }
        }


        private bool _IsNew = false;
        public bool IsNew {

            get { return _IsNew; }
            set {
                Set(() => IsNew, ref _IsNew, value);
            }
        }

        private string _wIsActivatePoker = string.Empty;
        public string wIsActivatePoker {

            get { return _wIsActivatePoker; }
            set {
                Set(() => wIsActivatePoker, ref _wIsActivatePoker, value);
            }
        }

        private bool _wIsInsurePoker = false;
        public bool wIsInsurePoker {

            get { return _wIsInsurePoker; }
            set {
                Set(() => wIsInsurePoker, ref _wIsInsurePoker, value);
            }
        }

        private bool _wIsPokerMNotic = false;
        public bool wIsPokerMNotic {

            get { return _wIsPokerMNotic; }
            set {
                Set(() => wIsPokerMNotic, ref _wIsPokerMNotic, value);
            }
        }

        private bool _wIsExcludePokerComm = false;
        public bool wIsExcludePokerComm {

            get { return _wIsExcludePokerComm; }
            set {
                Set(() => wIsExcludePokerComm, ref _wIsExcludePokerComm, value);
            }
        }

        private bool _wIsPokerShowWinPercent = false;
        public bool wIsPokerShowWinPercent {

            get { return _wIsPokerShowWinPercent; }
            set {
                Set(() => wIsPokerShowWinPercent, ref _wIsPokerShowWinPercent, value);
            }
        }

        private string _wPreLang = string.Empty;
        public string wPreLang {

            get { return _wPreLang; }
            set {
                Set(() => wPreLang, ref _wPreLang, value);
            }
        }

        #endregion


        #region uc

        private UcAgentViewModel __UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__UcAgentVM == null) {
                    __UcAgentVM = new UcAgentViewModel(this.FunctionCd) { VisAgentCodeText = Visibility.Collapsed };
                    __UcAgentVM.isUseCardCode = true;
                    __UcAgentVM.wIsEnabled = false;
                    __UcAgentVM.IsShowAgentRemark = false;
                }

                return __UcAgentVM;
            }
        }

        #endregion


        #region Command

        private ICommand _editGrid;

        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_SaveCommand() {

            SaveData();
            base.Run_SaveCommand();
        }

        private async void LoadData() {
            IsBusy = true;
            try {

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }


        private async void SaveData() {
            try {
                IsBusy = true;

                SetPokerAgentRt pRt = new SetPokerAgentRt();
                SetPokerAgentRp _rtn = new SetPokerAgentRp();
                List<PokerAgentItem> Item = new List<PokerAgentItem>();

                Item.Add(new PokerAgentItem {
                    AgentCodeIn = UcAgentVM.wAgentCodeIn,
                    PokerNickName = "",
                    IsActivatePoker = wIsActivatePoker == "Y" ? 'Y' : 'N',
                    IsInsurePoker = wIsInsurePoker ? 'Y' : 'N',
                    IsPokerMNotic = wIsPokerMNotic ? 'Y' : 'N',
                    PokerShowWinPercent = wIsPokerShowWinPercent ? 'Y' : 'N',
                    ExcludePokerComm = wIsExcludePokerComm ? 'Y' : 'N',
                    ProfilePic = PokerAgentData.ProfilePic,
                    PreferLang = wPreLang,
                    ChatID = PokerAgentData.ChatID,
                    ChatPW = PokerAgentData.ChatPW,
                    ChatToken = PokerAgentData.ChatToken,
                    ChatAuth = PokerAgentData.ChatAuth,
                    UpdBy = base.UpdateUserRid ?? 0,
                    UpdDT = DateTime.UtcNow.AddHours(8),
                    RecordState = ParamIn.bActionType == ActionType.EDIT ? "U" : "I"
                });
                pRt.pLst = Item.ToArray();

                _rtn = await _repository.SetPokerAgentAsync(pRt);

                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand(true);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rtn.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }



        #endregion
    }

}
