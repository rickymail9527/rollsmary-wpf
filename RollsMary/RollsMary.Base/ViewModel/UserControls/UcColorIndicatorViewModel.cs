using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Base.ViewModel.UserControls {

    public class UcColorIndicatorViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<UcColorIndicatorViewModel>(TypeKey);
        }

        #region private properties
        #endregion private properties

        #region requests
        #endregion requests

        //Constructor
        public UcColorIndicatorViewModel() {
        }


        #region commands
        #endregion commands

        #region getters and setters
        private List<Option> __colorDataList = null;
        public List<Option> ColorDataList {
            get { return __colorDataList; }
            set { Set(() => ColorDataList, ref __colorDataList, value); }
        }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COLOR_INDICATOR;
            ModuleTitle = "Uc Color Indicator";
        }
        #endregion public functions

        #region private functions
        #endregion private functions

    }
}