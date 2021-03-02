using RollsMary.Settlement.Model;
using RollsMary.Settlement.Model.Messages;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace RollsMary.Settlement.ViewModel {
    public class ShowErrorMsgLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<ShowErrorMsgLstViewModel>(TypeKey);
        }

        #region getters and setters
        private ObservableCollection<ErrorMessageLstViewResult> _ErrorMessageResult;
        public ObservableCollection<ErrorMessageLstViewResult> ErrorMessageResult {
            get { return _ErrorMessageResult; }
            set { Set(() => ErrorMessageResult, ref _ErrorMessageResult, value); }
        }
        #endregion

        #region public Function
        public override void Set_ViewModel() {
            //@@ModuleTitle = Lang.txtError;
            TitleName = Lang.txtError;
            base.Set_ViewModel();
        }
        public override void Preload() {
            LoadData();
            base.Preload();
        }
        private void LoadData() {
            if (ParamIn is LstViewErrorMessage) {
                ErrorMessageResult = (ParamIn as LstViewErrorMessage).ErrorMessageResult;
            }
        }

        //public override void Run_ListViewExportCommand(object pListView) {
        //    base.Base_ListViewExport<ErrorMessageLstViewResult>(pListView);
        //}

        #endregion
    }
}
