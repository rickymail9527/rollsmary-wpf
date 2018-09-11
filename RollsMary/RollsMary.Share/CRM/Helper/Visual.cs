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

        public void AddChildren<T1, T2>(Grid parent, Type childrenType, T1 parameter1, T2 parameter2) {
            parent.Children.Add(Activator.CreateInstance(childrenType, parameter1, parameter2) as FrameworkElement);
        }

        public void AddChildren<T1, T2, T3>(Grid parent, Type childrenType, T1 parameter1, T2 parameter2, T3 parameter3) {
            parent.Children.Add(Activator.CreateInstance(childrenType, parameter1, parameter2, parameter3) as FrameworkElement);
        }
    }
}
