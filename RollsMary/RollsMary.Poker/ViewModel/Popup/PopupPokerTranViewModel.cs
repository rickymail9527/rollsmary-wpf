using GalaSoft.MvvmLight.Command;
using RollsMary.Poker.PokerService;
using RollsMary.Poker.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Linq;
namespace RollsMary.Poker.ViewModel {
    /// <summary>
    /// 戶口資料 > 戶口列表
    /// </summary>
    public class PopupPokerTranViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PokerLstViewModel>(TypeKey);

        }

        private IPokerRepository _repository;

        public PopupPokerTranViewModel(IPokerRepository pRepository) { _repository = pRepository; }

        public override void Set_ViewModel() {


            FunctionCd = ViewModelCode.POPUPPOKERTRAN;
            SetDtlTitleName(Lang.typePOKERLST_Core);
            ModuleTitle = Lang.typePOKERLST_Core;
            this.TitleName = Lang.typePOKERLST_Core;
            base.Set_ViewModel();
        }
        public override void Preload() {
            if (ParamIn.bCompNo != 0) {
                CompNo = ParamIn.bCompNo;
            }
            LoadData();
            base.Preload();
        }


        #region private

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }


        private DataList<GetPokerTranLstResult> _PokerTranLst = new DataList<GetPokerTranLstResult>();
        public DataList<GetPokerTranLstResult> PokerTranLst {
            get { return _PokerTranLst; }
            set {
                Set(() => PokerTranLst, ref _PokerTranLst, value);
            }
        }


        private GetPokerTranLstResult __PokerTranData = new GetPokerTranLstResult();
        public GetPokerTranLstResult PokerTranData {
            get { return __PokerTranData; }
            set {
                Set(() => PokerTranData, ref __PokerTranData, value);
            }
        }

        private int __CompNo = 0;
        public int CompNo {
            get { return __CompNo; }
            set {
                Set(() => CompNo, ref __CompNo, value);
            }
        }

        #endregion


        #region uc
        #endregion


        #region Command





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

        protected RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => PopupClose(true))
                       );
            }
        }

        protected RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }

        public override void PopupClose(bool pResult = false) {
            if (PokerTranData != null) {
                ParamOut = new ModelBase() { bData = PokerTranData };
            }
            base.PopupClose(pResult);
        }




        private void LoadData() {
            try {

                GetPokerTranLstRt _rt = new GetPokerTranLstRt() {
                    pAgentCodeIn = "",
                    pTranAgentRecStatus = "",
                    pCompNo = CompNo,
                    pFromDate = null,
                    pToDate = null,
                    pCurrCode = "",
                    pRecStage = "",
                    pTableCodeIn = ""
                };

                GetPokerTranLstRp _rtn = new GetPokerTranLstRp();

                _rtn = _repository.GetPokerTranLst(_rt);

                if (_rtn.msg == "OK") {

                    PokerTranLst = new DataList<GetPokerTranLstResult>(_rtn.wLst.Where(q => q.RecStage == "OPEN" || q.RecStage == "PENDING"));
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);

                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + ex.Message);

            } finally {
            }

        }






        #endregion

        #region Data Binding
        #endregion


    }

}
