using RollsMary.Place.Model;
using RollsMary.Place.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
namespace RollsMary.Place.ViewModel {
    public class EditRouteMachineBettingViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<EditRouteMachineBettingViewModel>(TypeKey);
        }

        #region private properties
        private IPlaceRepository __repository;
        #endregion private properties

        #region Constructor
        public EditRouteMachineBettingViewModel(IPlaceRepository pRepository) {
            __repository = pRepository;
        }
        #endregion

        #region getters and setters
        private long? _AdmissionID;
        public long? AdmissionID {
            get {
                return _AdmissionID;
            }
            set { Set(() => AdmissionID, ref _AdmissionID, value); }
        }
        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EDITROUTEMACHINEBETTING;
            ModuleTitle = Lang.typeEDITROUTEMACHINEBETTING_Core;
            TitleName = Lang.typeEDITROUTEMACHINEBETTING_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
        }

        public override bool Before_SearchCommand() {
            if ((AdmissionID ?? 0) == 0) {
                ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.txtSession);
                return false;
            }

            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchData();
            base.Run_SearchCommand();
        }

        //public override bool Before_SaveCommand() {

        //    if ((AdmissionID ?? 0) == 0) {
        //        ShowMessage(DialogType.Warning, Lang.msgInfoPlsInput + Lang.txtSession);
        //        return false;
        //    }

        //    return base.Before_SaveCommand();
        //}

        //public override void Run_SaveCommand() {
        //    SearchData();
        //    base.Run_SaveCommand();
        //}

        public override void Run_ResetCommand() {
            ResetData();
            base.Run_ResetCommand();
        }


        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
        }
        #endregion

        #region private

        private void SearchData() {
            CreatePage(typeof(View.EditRouteMachineBettingDtlView).Module.Name, typeof(View.EditRouteMachineBettingDtlView).FullName, ViewModelCode.EDITROUTEMACHINEBETTINGDTL, new EditRouteMachineBettingModel() {
                AdmissionID = AdmissionID,
                ActionCd = base.UpdateUserActionCd
            });
        }

        private void ResetData() {
            AdmissionID = null;
        }
        #endregion
    }
}
