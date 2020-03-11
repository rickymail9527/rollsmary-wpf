using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PokerLevelViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerLevelViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PokerLevelViewModel(IPokerRepository pRepository) {
            _repository = pRepository;
        }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POKERLEVEL;
            SetDtlTitleName(Lang.typePOKERLEVEL_Core);
            ModuleTitle = Lang.typePOKERLEVEL_Core;
            this.TitleName = Lang.typePOKERLEVEL_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {

            // Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();
            LoadData(true);
        }


        #region private


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            LoadData(true);
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private DataList<GetPokerLevelResult> _allPokerLevelList = new DataList<GetPokerLevelResult>();
        public DataList<GetPokerLevelResult> allPokerLevelList {
            get { return _allPokerLevelList; }
            set {
                Set(() => allPokerLevelList, ref _allPokerLevelList, value);
            }
        }


        private GetPokerLevelResult _SelectedPokerLevelList = new GetPokerLevelResult();
        public GetPokerLevelResult SelectedPokerLevelList {
            get { return _SelectedPokerLevelList; }
            set {
                Set(() => SelectedPokerLevelList, ref _SelectedPokerLevelList, value);
            }
        }



        #endregion


        #region uc
        #endregion


        #region Command

        public override void Run_AddCommand() {

            base.Run_AddCommand();
        }

        public override void Run_SearchCommand() {
            LoadData(true);
            base.Run_SearchCommand();
        }

        private async void LoadData(bool search = false) {
            IsBusy = true;
            try {
                GetPokerLevelRt PokerLevelRt = new GetPokerLevelRt() { };
                PokerLevelRt.pRowID = 0;

                GetPokerLevelRp GetPokerLevelLst = await _repository.GetPokerLevelAsync(PokerLevelRt);
                if (GetPokerLevelLst.wRecordCount > 0) {
                    allPokerLevelList = new DataList<GetPokerLevelResult>(GetPokerLevelLst.wLst);

                } else {
                    allPokerLevelList = new DataList<GetPokerLevelResult>();
                }
                Set_CommandEnable(CommandLst.SaveCommand, true, false);
                Set_CommandEnable(CommandLst.SearchCommand, true, false);
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
                IsBusy = false;
            }

        }


        #endregion

        #region Data Binding
        #endregion


    }

}
