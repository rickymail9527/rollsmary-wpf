using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model.Messages;
using RollsMary.Marker.MarkerService;
using RollsMary.Marker.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Marker.ViewModel.Popup {
    /// <summary>
    /// Popup/PrintPreview***相關的頁面已經不用，改爲用RollsMary.Base.ViewModel.Popup.PrintLayoutViewModel
    /// </summary>
    public class PrintPreviewMarker_GhenLangViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.PRINTPREVIEWMARKER_GHENLANG;
            //ModuleTitle = "Print Preview Marker";
            //@@ModuleTitle = Lang.PrintPreview;

            base.TitleName = Lang.PrintPreview;
            base.Set_ViewModel();
        }

        #region getter and setter
        #endregion
        
    }
}
