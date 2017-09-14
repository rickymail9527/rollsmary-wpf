using System.Text.RegularExpressions;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Base.View {

    public partial class BaseCore : UserControl {

        public BaseCore() {
            this.Loaded += BaseCore_Loaded;

        }



        private void BaseCore_Loaded(object sender, System.Windows.RoutedEventArgs e) {
            var _viewModel = (ViewModel.ViewModelBase)DataContext;
            if (_viewModel != null) {
                //if (!_viewModel.IsLoaded) {
                //    _viewModel.Preload();
                //}
                // _viewModel.IsLoaded = true;
            }
        }


        public void NumberValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex(@"/^[-+]?[0-9]*\.?[0-9]+$/");
            e.Handled = regex.IsMatch(e.Text);
        }

        public void PositiveIntValidationTextBox(object sender, TextCompositionEventArgs e) {
            string _controlFullText = e.ControlText + e.Text;

            int _d = 0;
            if (int.TryParse(_controlFullText, out _d))
                e.Handled = _d < 0;
            else
                e.Handled = true;
        }

        public void CharValidationTextBox(object sender, TextCompositionEventArgs e) {
            Regex regex = new Regex("[^a-zA-Z]+");
            e.Handled = regex.IsMatch(e.Text);
        }

        public virtual void ResetViewModel() {
            return;
            if (this.DataContext != null) {
                ((ViewModel.ViewModelBase)DataContext).Cleanup();
                this.DataContext = null;
            }
        }

    }
}