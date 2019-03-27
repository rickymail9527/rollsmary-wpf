using RollsMary.Base.View;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Rolling.View {
    /// <summary>
    /// Interaction logic for PitRequestLstView.xaml
    /// </summary>
    public partial class PitRequestLstView : BaseCore {
        public PitRequestLstView() {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PitRequestLst(null);
            InitializeComponent();
        }

        public PitRequestLstView(string pKey = null) {
            this.DataContext = Rolling.ViewModel.ViewModelLocator.PitRequestLst(pKey);
            InitializeComponent();
        }

        public override void ResetViewModel() {
            base.ResetViewModel();
            this.DataContext = ViewModel.ViewModelLocator.PitRequestLst(null);
        }

        private void SelectRowDetails(object sender, MouseButtonEventArgs e) {
            var row = sender as DataGridRow;
            row.Focusable = true;
            bool focused = row.Focus();

            // Creating a FocusNavigationDirection object and setting it to a
            // local field that contains the direction selected.
            FocusNavigationDirection focusDirection = FocusNavigationDirection.Next;

            // MoveFocus takes a TraveralReqest as its argument.
            TraversalRequest request = new TraversalRequest(focusDirection);

            // Gets the element with keyboard focus.
            UIElement elementWithFocus = Keyboard.FocusedElement as UIElement;

            // Change keyboard focus.
            if (elementWithFocus != null) {
                elementWithFocus.MoveFocus(request);
            }
        }


    }
}
