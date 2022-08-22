using RollsMary.Base.SystemClass;
using RollsMary.Base.View;
using System.Windows;

namespace RollsMary.Place.View {

    /// <summary>
    /// Description for PlaceRemarkView.
    /// </summary>
    public partial class PlaceFloorPlanView : BaseCore {

        public PlaceFloorPlanView() {
            this.DataContext = ViewModel.ViewModelLocator.PlaceFloorPlan(null);
            InitializeComponent();
        }

        public PlaceFloorPlanView(string pKey = null) {
            this.DataContext = ViewModel.ViewModelLocator.PlaceFloorPlan(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PlaceFloorPlan(null);
        }

        private void DesignerCanvas_Loaded(object sender, RoutedEventArgs e) {
            DesignerCanvas myDesignerCanvas = sender as DesignerCanvas;

            this.zoomBox.DesignerCanvas = myDesignerCanvas;
        }
    }
}