using System;
using System.Windows;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        public System.Windows.Media.Visual SearchVisualControl(string pName) {
            return SearchVisualControl(Application.Current.Windows[1].Content, pName);
            //return SearchVisualControl(ParentWindow.Content, pName);

            ((System.Windows.Controls.Control)Application.Current.Windows[1].Content).FindName(pName);
        }

        public System.Windows.Media.Visual SearchVisualControl(object Ctl, string pName) {
            switch (Ctl.GetType().ToString()) {
                case "System.Windows.Controls.DockPanel":
                    foreach (object item in ((System.Windows.Controls.DockPanel)Ctl).Children) {
                        if (item.GetType().ToString() != "System.Windows.Controls.StackPanel")
                        if (SearchVisualControl(item, pName) != null) {
                            return SearchVisualControl(item, pName);
                        }
                    }
                    break;
                case "System.Windows.Controls.StackPanel":
                    foreach (object item in ((System.Windows.Controls.StackPanel)Ctl).Children) {
                        if (SearchVisualControl(item, pName) != null) {
                            return SearchVisualControl(item, pName);
                        }
                    }
                    break;
                case "System.Windows.Controls.ContentControl":
                    if (SearchVisualControl(((System.Windows.Controls.ContentControl)Ctl).Content, pName) != null) {
                        return SearchVisualControl(((System.Windows.Controls.ContentControl)Ctl).Content, pName);
                    }
                    break;
                case "System.Windows.Controls.ScrollViewer":
                    if (SearchVisualControl(((System.Windows.Controls.ScrollViewer)Ctl).Content, pName) != null) {
                        return SearchVisualControl(((System.Windows.Controls.ContentControl)Ctl).Content, pName);
                    }
                    break;
                case "System.Windows.Controls.Border":
                    return SearchVisualControl(((System.Windows.Controls.Border)Ctl).Child, pName);
                case "System.Windows.Documents.AdornerDecorator":
                    //foreach (object item in ((System.Windows.Documents.AdornerDecorator)Ctl)) {
                    //    if (SearchVisualControl(item, pName) != null) {
                    //        return SearchVisualControl(item, pName);
                    //    }
                    //}
                    //.FindName(pName) != null) {
                        //return (System.Windows.Media.Visual)((System.Windows.Documents.AdornerDecorator)Ctl).FindName(pName);
                    return SearchVisualControl(((System.Windows.Documents.AdornerDecorator)Ctl).Child, pName);
                default:
                    if (Ctl is System.Windows.Controls.Control) {
                        if (((System.Windows.Controls.Control)Ctl).FindName(pName) != null) {
                            return (System.Windows.Media.Visual)((System.Windows.Controls.Control)Ctl).FindName(pName);
                        }
                    }
                    break;

            }
            return null;
        }
    }
}