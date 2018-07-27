using System;
using System.Windows;
using System.Windows.Controls;

namespace RollsMary.Share.CRM.Helper {
    public sealed class Visual {
        public static Visual Panel { get; } = new Visual();

        private Visual() { }

        public void AddChildren(Grid parent, Type childrenType) {
            parent.Children.Add(Activator.CreateInstance(childrenType) as FrameworkElement);
        }

        public void AddChildren<T>(Grid parent, Type childrenType, T parameter) {
            parent.Children.Add(Activator.CreateInstance(childrenType, parameter) as FrameworkElement);
        }
    }
}
