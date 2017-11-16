using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Base.SystemClass {
    public class CanvasLst : Canvas {

        public static readonly DependencyProperty TextBoxLst =
           DependencyProperty.RegisterAttached("Enter", typeof(), typeof(CanvasLst)
           , new PropertyMetadata(null, OnBoundEnterChanged));

        public static ICommand GetTextBoxLst(DependencyObject dp) {
            return (ICommand)dp.GetValue(Enter);
        }

        public static void SetTextBoxLst(DependencyObject dp, ICommand value) {
            dp.SetValue(Enter, value);
        } 
    }
}
