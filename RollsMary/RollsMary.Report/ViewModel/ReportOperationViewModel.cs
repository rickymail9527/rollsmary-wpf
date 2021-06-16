using RollsMary.Base.ViewModel;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;

namespace RollsMary.Report.ViewModel {

    public class ReportOperationViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ReportOperationViewModel>(TypeKey);
        }

        #region private properties
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public ReportOperationViewModel() {
        }


        #region commands
        #endregion commands

        #region getters and setters
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.REPORTOPERATION;
            TitleName = "";
        }

        public override void Preload() {
            if (ParamIn != null && ParamIn as ModelBase != null && ParamIn.bData as byte[] != null)
                Open_Files(ParamIn.bData as byte[], ParamIn.bFunctionCd, ParamIn.bActionType == ActionType.EXPORT ? ExportFileType.EXCEL : ExportFileType.PDF, 0);

            Run_CloseCommand();
        }
        #endregion public functions

        #region private functions
        #endregion private functions

    }
}