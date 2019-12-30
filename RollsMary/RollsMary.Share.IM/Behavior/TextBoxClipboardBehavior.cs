using RollsMary.Share.IM.ViewModel;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Interactivity;

namespace RollsMary.Share.IM.Behavior {
    public class TextBoxClipboardBehavior : Behavior<TextBox> {
        protected override void OnAttached() {
            base.OnAttached();

            //CommandBinding CopyCommandBinding = new CommandBinding(
            //    ApplicationCommands.Copy,
            //    CopyCommandExecuted,
            //    CopyCommandCanExecute);
            //AssociatedObject.CommandBindings.Add(CopyCommandBinding);

            //CommandBinding CutCommandBinding = new CommandBinding(
            //    ApplicationCommands.Cut,
            //    CutCommandExecuted,
            //    CutCommandCanExecute);
            //AssociatedObject.CommandBindings.Add(CutCommandBinding);

            CommandBinding PasteCommandBinding = new CommandBinding(
                ApplicationCommands.Paste,
                PasteCommandExecuted,
                PasteCommandCanExecute);
            AssociatedObject.CommandBindings.Add(PasteCommandBinding);

            //AssociatedObject.TextChanged += AssociatedObject_TextChanged;
        }

        private void AssociatedObject_TextChanged(object sender, TextChangedEventArgs e) {
            //TextBox tb = sender as TextBox;
            //if (tb != null) {
            //    tb.CaretIndex = tb.Text.Length;
            //}
        }

        private void CopyCommandExecuted(object target, ExecutedRoutedEventArgs e) {
            //TextBox tb = target as TextBox;

            //if (!string.IsNullOrEmpty(tb.SelectedText)) {
            //    Clipboard.SetText(tb.SelectedText);
            //} else {
            //    Clipboard.SetText(tb.Text);
            //}
            //e.Handled = true;
        }

        private void CopyCommandCanExecute(object target, CanExecuteRoutedEventArgs e) {
            //e.CanExecute = true;
            //e.Handled = true;
        }

        private void CutCommandExecuted(object target, ExecutedRoutedEventArgs e) {
            //TextBox tb = target as TextBox;

            //if (!string.IsNullOrEmpty(tb.SelectedText)) {
            //    Clipboard.SetText(tb.SelectedText);
            //} else {
            //    Clipboard.SetText(tb.Text);
            //}

            //e.Handled = true;
        }

        private void CutCommandCanExecute(object target, CanExecuteRoutedEventArgs e) {
            //e.CanExecute = true;
            //e.Handled = true;
        }


        private void PasteCommandExecuted(object target, ExecutedRoutedEventArgs e) {
            WeChatWindowViewModel vm = AssociatedObject.DataContext as WeChatWindowViewModel;
            TextBox tb = target as TextBox;
            if (vm != null && tb != null && vm.CanPasteFromClipboard) {
                vm.PasteFromClipboard(tb);
                e.Handled = true;
            }
        }

        private void PasteCommandCanExecute(object target, CanExecuteRoutedEventArgs e) {
            WeChatWindowViewModel vm = AssociatedObject.DataContext as WeChatWindowViewModel;
            if (vm != null) {
                e.CanExecute = vm.CanPasteFromClipboard;
                e.Handled = true;
            }
        }
    }
}
