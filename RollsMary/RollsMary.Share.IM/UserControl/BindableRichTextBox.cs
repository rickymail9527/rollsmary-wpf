using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;

namespace RollsMary.Share.IM.UserControl {
    public class BindableRichTextBox : RichTextBox {
        public static readonly DependencyProperty BindableDocumentProperty =
            DependencyProperty.Register("BindableDocument", typeof(FlowDocument),
            typeof(BindableRichTextBox), new FrameworkPropertyMetadata
            (null, new PropertyChangedCallback(OnDocumentChanged)));

        public FlowDocument BindableDocument {
            get {
                return (FlowDocument)this.GetValue(BindableDocumentProperty);
            }

            set {
                this.SetValue(BindableDocumentProperty, value);
            }
        }

        public static void OnDocumentChanged(DependencyObject obj,
            DependencyPropertyChangedEventArgs args) {
            RichTextBox rtb = (RichTextBox)obj;
            rtb.Document = (FlowDocument)args.NewValue;

        }
    }
}
