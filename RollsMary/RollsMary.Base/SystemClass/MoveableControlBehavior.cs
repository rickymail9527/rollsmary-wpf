using RollsMary.Base.BaseService;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Interactivity;

namespace RollsMary.Base.SystemClass {
    public class MoveableControlBehavior : Behavior<FrameworkElement> {
        private bool mouseDown;
        private double deltaX;
        private double deltaY;

        protected override void OnAttached() {
            var canvas = AssociatedObject.Parent as Canvas;
            AssociatedObject.MouseLeftButtonDown += (s, e) => {
                mouseDown = true;
                var mouseTop = e.GetPosition(canvas).Y;
                var mouseLeft = e.GetPosition(canvas).X;
                var left = (AssociatedObject.DataContext as PrintoutAlignTypesRt).Left;
                var top = (AssociatedObject.DataContext as PrintoutAlignTypesRt).Top;
                deltaX = left - mouseLeft;
                deltaY = top - mouseTop;
                AssociatedObject.CaptureMouse();
            };
            AssociatedObject.MouseMove += (s, e) => {
                if (!mouseDown) return;
                var mouseTop = e.GetPosition(canvas).Y;
                var mouseLeft = e.GetPosition(canvas).X;
                var elementLeft = mouseLeft + deltaX;
                var elementTop = mouseTop + deltaY;
                (AssociatedObject.DataContext as PrintoutAlignTypesRt).Left = (int)elementLeft;
                (AssociatedObject.DataContext as PrintoutAlignTypesRt).Top = (int)elementTop;
            };
            AssociatedObject.MouseLeftButtonUp += (s, e) => {
                mouseDown = false;
                AssociatedObject.ReleaseMouseCapture();
            };
        }
    }
}
