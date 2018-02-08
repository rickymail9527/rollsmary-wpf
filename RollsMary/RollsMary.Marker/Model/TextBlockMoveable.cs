using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Input;

namespace RollsMary.Marker.Model {
    public class TextBlockMoveable : Button {
        private double _x;
        private double _y;
        private double _cx;
        private double _cy;
        private Panel _parent;
        public TextBlockMoveable() {
            this.Padding = new System.Windows.Thickness(0);
            this.FocusVisualStyle = null;
            var str = this.Content;
            var ctl = new ControlTemplate(typeof(Button));
            Binding binding = new Binding();
            binding.Source = this;
            binding.Mode = BindingMode.TwoWay;
            binding.Path = new PropertyPath("Content", 0);
            binding.UpdateSourceTrigger = UpdateSourceTrigger.PropertyChanged;
            FrameworkElementFactory eleFactory = new FrameworkElementFactory(typeof(TextBlock), "TextBlock");
            eleFactory.SetBinding(TextBlock.TextProperty, binding);
            ctl.VisualTree = eleFactory;
            this.Template = ctl;

            this.AddHandler(Button.MouseLeftButtonDownEvent, new MouseButtonEventHandler(TextBlockMoveable_MouseDown), true);
        }

        private void TextBlockMoveable_MouseDown(object sender, MouseButtonEventArgs e) {
            _x = Convert.ToDouble(this.GetValue(Canvas.LeftProperty));
            _y = Convert.ToDouble(this.GetValue(Canvas.TopProperty));
            var sx = _x.ToString();
            var sy = _y.ToString();
            var t = double.TryParse(sx, out _x);
            if (double.IsNaN(_x)) { _x = 0; }
            if (double.IsNaN(_y)) { _y = 0; }

            if (_parent == null) {
                _parent = this.Parent as Panel;
            }
            var pt = e.GetPosition(_parent);
            _cx = pt.X;
            _cy = pt.Y;
            //_parent.MouseMove += _parent_MouseMove;
            _parent.AddHandler(Button.MouseMoveEvent, new MouseEventHandler(_parent_MouseMove), true);
            //_parent.MouseUp += _parent_MouseUp;
            _parent.AddHandler(Button.MouseUpEvent, new MouseButtonEventHandler(_parent_MouseUp), true);
            this.MouseUp += TextBlockMoveable_MouseUp;
            this.AddHandler(Button.MouseLeftButtonUpEvent, new MouseButtonEventHandler(TextBlockMoveable_MouseUp), true);
            this.BorderThickness = new Thickness(2);
            this.BorderBrush = System.Windows.Media.Brushes.Red;
        }

        private void TextBlockMoveable_MouseMove(object sender, MouseEventArgs e) {

        }

        private void TextBlockMoveable_MouseUp(object sender, MouseButtonEventArgs e) {
            UnRegisterEvent();
        }

        private void _parent_MouseMove(object sender, MouseEventArgs e) {
            var pt = e.GetPosition(_parent);
            var cx = _x + (pt.X - _cx);
            var cy = _y + (pt.Y - _cy);

            if (cx + this.ActualWidth > _parent.ActualWidth) {
                cx = _parent.ActualWidth - this.ActualWidth;
            }
            if (cx < 0) {
                cx = 0;
            }
            if (cy + this.ActualHeight > _parent.ActualHeight) {
                cy = _parent.ActualHeight - this.ActualHeight;
            }
            if (cy < 0) {
                cy = 0;
            }
            this.SetValue(Canvas.LeftProperty, cx);
            this.SetValue(Canvas.TopProperty, cy);
        }

        private void _parent_MouseUp(object sender, MouseEventArgs e) {
            UnRegisterEvent();
        }

        private void UnRegisterEvent() {
            _parent.RemoveHandler(Button.MouseMoveEvent, new MouseEventHandler(_parent_MouseMove));
            //_parent.MouseMove -= _parent_MouseMove;
            _parent.MouseUp -= _parent_MouseUp;
            _parent.RemoveHandler(Button.MouseUpEvent, new MouseButtonEventHandler(_parent_MouseUp));
            this.MouseUp -= TextBlockMoveable_MouseUp;
            this.RemoveHandler(Button.MouseUpEvent, new MouseButtonEventHandler(TextBlockMoveable_MouseUp));
            this.BorderThickness = new Thickness(0);
        }

    }
}
