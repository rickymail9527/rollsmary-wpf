using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.Store.Model.Message;
using RollsMary.Store.Service;

namespace RollsMary.Store.ViewModel.Popup {
    public class PrintPreviewChipTran_JYHViewModel : RollsMary.Base.ViewModel.ViewModelPrintoutBase<PrintPreviewChipTran_JYHMessage> {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PrintPreviewChipTran_JYHViewModel>(TypeKey);
        }

        private IStoreRepository _repository;
        public PrintPreviewChipTran_JYHViewModel(IStoreRepository pRepository) {
            _repository = pRepository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIECHIPTRAN;
            //ModuleTitle = "Print Preview ChipTran_JYH";
            ModuleTitle = Lang.PrintPreview;
            base.TitleName = Lang.PrintPreview;

            base.Set_ViewModel();
        }

        protected override async void LoadData() {
            base.LoadData();
            DataBind();
        }

        private void DataBind() {

        }
    }
}
