using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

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

        public static DependencyObject GetAncestor(DependencyObject obj) => (DependencyObject)obj.GetValue(AncestorProperty);
        public static readonly DependencyProperty AncestorProperty = DependencyProperty.RegisterAttached("Ancestor", typeof(DependencyObject), typeof(Visual));

        public static string GetAncestorName(DependencyObject obj) => (string)obj.GetValue(AncestorNameProperty);
        public static void SetAncestorName(DependencyObject obj, string value) => obj.SetValue(AncestorNameProperty, value);
        public static DependencyProperty AncestorNameProperty = DependencyProperty.RegisterAttached("AncestorName", typeof(string), typeof(Visual), new PropertyMetadata((sender, e) => {
            var _fe = sender as FrameworkElement;
            if (_fe != null) {
                if (_fe.IsLoaded) {
                    _fe.SetValue(AncestorProperty, FindVisualAncestor(_fe, (string)e.NewValue));
                } else {
                    _fe.Loaded += (sender0, e0) => (sender0 as DependencyObject).SetValue(AncestorProperty, FindVisualAncestor(_fe, (string)e.NewValue));
                }
            }
        }));

        public static Type GetAncestorType(DependencyObject obj) => (Type)obj.GetValue(AncestorTypeProperty);
        public static void SetAncestorType(DependencyObject obj, Type value) => obj.SetValue(AncestorTypeProperty, value);
        public static readonly DependencyProperty AncestorTypeProperty = DependencyProperty.RegisterAttached("AncestorType", typeof(Type), typeof(Visual), new FrameworkPropertyMetadata((sender, e) => {
            var _fe = sender as FrameworkElement;
            if (_fe != null && string.IsNullOrWhiteSpace(GetAncestorName(_fe))) {
                if (_fe.IsLoaded) {
                    _fe.SetValue(AncestorProperty, FindVisualAncestor(_fe, e.NewValue as Type, GetAncestorLevel(_fe)));
                } else {
                    _fe.Loaded += (sender0, e0) => (sender0 as DependencyObject).SetValue(AncestorProperty, FindVisualAncestor(_fe, e.NewValue as Type, GetAncestorLevel(_fe)));
                }
            }
        }));

        public static int GetAncestorLevel(DependencyObject obj) => (int)obj.GetValue(AncestorLevelProperty);
        public static void SetAncestorLevel(DependencyObject obj, int value) => obj.SetValue(AncestorLevelProperty, value);
        public static readonly DependencyProperty AncestorLevelProperty = DependencyProperty.RegisterAttached("AncestorLevel", typeof(int), typeof(Visual), new PropertyMetadata(1), new ValidateValueCallback(value => (int)value >= 1));

        public static DependencyObject FindVisualAncestor(FrameworkElement Target, string AncestorName) {
            DependencyObject _Ancestor = null;

            if (Target != null && !string.IsNullOrWhiteSpace(AncestorName)) {
                var _parent = VisualTreeHelper.GetParent(Target) as FrameworkElement;
                if (_parent?.Name == AncestorName) {
                    _Ancestor = _parent;
                } else {
                    _Ancestor = FindVisualAncestor(_parent, AncestorName);
                }
            }

            return _Ancestor;
        }

        public static DependencyObject FindVisualAncestor(FrameworkElement Target, Type AncestorType, int AncestorLevel) {
            DependencyObject _Ancestor = null;

            if (Target != null && AncestorType != null && AncestorLevel >= 1) {
                var _parent = VisualTreeHelper.GetParent(Target) as FrameworkElement;
                if (_parent?.GetType() == AncestorType) {
                    if (AncestorLevel == 1) {
                        _Ancestor = _parent;
                    } else {
                        _Ancestor = FindVisualAncestor(_parent, AncestorType, AncestorLevel - 1);
                    }
                } else if (_parent?.Parent?.GetType() == AncestorType) {
                    _parent = _parent.Parent as FrameworkElement;
                    if (AncestorLevel == 1) {
                        _Ancestor = _parent;
                    } else {
                        _Ancestor = FindVisualAncestor(_parent, AncestorType, AncestorLevel - 1);
                    }
                } else {
                    _Ancestor = FindVisualAncestor(_parent, AncestorType, AncestorLevel);
                }
            }

            return _Ancestor;
        }
    }
}
