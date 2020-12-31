using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using RollsMary.TeleBet.Service;
using RollsMary.TeleBet.TelebetService;
using System.Linq;

namespace RollsMary.TeleBet.ViewModel.Popup {
    public class PopupTelebetAccountImgViewModel : ViewModelBase {
        public override void Cleanup() {
            if (UcPagerVM != null) {
                UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupTelebetAccountImgViewModel>(TypeKey);
        }

        private TelebetRepository __repository = new TelebetRepository();

        public PopupTelebetAccountImgViewModel() {

        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.POPUPTELEBETACCOUNTIMG;
            ModuleTitle = Lang.txtUploadID2;
            TitleName = Lang.txtUploadID2;

            base.Set_ViewModel();
        }

        public override void Preload() {
            //if (ParamIn != null) {
            //    UcPagerVM.PageNum = 1;
            //}
            LoadImages();

            base.Preload();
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

        private GetDocumentByRefRidResult __DocumentByRefRidResultFront;
        public GetDocumentByRefRidResult DocumentByRefRidResultFront {
            get { return __DocumentByRefRidResultFront; }
            set { Set(() => DocumentByRefRidResultFront, ref __DocumentByRefRidResultFront, value); }
        }

        private GetDocumentByRefRidResult __DocumentByRefRidResultBack;
        public GetDocumentByRefRidResult DocumentByRefRidResultBack {
            get { return __DocumentByRefRidResultBack; }
            set { Set(() => DocumentByRefRidResultBack, ref __DocumentByRefRidResultBack, value); }
        }

        void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                    //LoadImages();
                    break;
            }
        }

        private async void LoadImages() {
            IsBusy = true;

            try {
                GetDocumentByRefRidRp rp = new GetDocumentByRefRidRp();

                rp = await __repository.GetDocumentByRefRidAsync(new GetDocumentByRefRidRt { pRefRID = ParamIn.bRowID, pCategory = "TELEBET_REQ_ACCOUNT", pSizeType = "O" });
                if (rp.msg == "OK") {
                    DocumentByRefRidResultFront = rp.wLst.Where(w => w.DocType == "ID").FirstOrDefault();
                    DocumentByRefRidResultBack = rp.wLst.Where(w => w.DocType == "ID2").FirstOrDefault();
                } else {
                    ShowMessage(DialogType.Warning, rp.msg);
                }



            } catch (System.Exception) {

                throw;
            } finally {
                IsBusy = false;
            }



        }

    }
}

