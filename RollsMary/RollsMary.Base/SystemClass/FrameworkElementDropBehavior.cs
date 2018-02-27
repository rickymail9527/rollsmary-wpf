using RollsMary.Base.Model;
using RollsMary.Share;
using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Interactivity;
using System.Windows.Media;

namespace RollsMary.Base.SystemClass {

    public class FrameworkElementDropBehavior : Behavior<FrameworkElement> {
        private Type dataType; //the type of the data that can be dropped into this control
        private FrameworkElementAdorner adorner;

        protected override void OnAttached() {
            base.OnAttached();

            this.AssociatedObject.AllowDrop = true;
            this.AssociatedObject.DragEnter += new DragEventHandler(AssociatedObject_DragEnter);
            this.AssociatedObject.DragOver += new DragEventHandler(AssociatedObject_DragOver);
            this.AssociatedObject.DragLeave += new DragEventHandler(AssociatedObject_DragLeave);
            this.AssociatedObject.Drop += new DragEventHandler(AssociatedObject_Drop);
            this.AssociatedObject.MouseEnter += AssociatedObject_MouseEnter;
            this.AssociatedObject.MouseLeave += AssociatedObject_MouseLeave;
        }

        private void AssociatedObject_MouseLeave(object sender, System.Windows.Input.MouseEventArgs e) {
            IDropable target = this.AssociatedObject.DataContext as IDropable;

            if(target != null)
                target.TouchUp(this.AssociatedObject);
        }

        private void AssociatedObject_MouseEnter(object sender, System.Windows.Input.MouseEventArgs e) {
            IDropable target = this.AssociatedObject.DataContext as IDropable;

            if (target != null)
                target.TouchDown(this.AssociatedObject);
        }

        private void AssociatedObject_Drop(object sender, DragEventArgs e) {
            if (dataType != null) {
                //if the data type can be dropped
                foreach (string _s in e.Data.GetFormats()) {
                    if (e.Data.GetDataPresent(_s)) {
                        if (e.Data.GetData(_s) as FrameworkElement != null) {
                            FrameworkElement _fe = e.Data.GetData(_s) as FrameworkElement;
                            if (_fe.DataContext != null) {
                                FrameworkElement _assoicatedFe = AssociatedObject as FrameworkElement;
                                if (_assoicatedFe == null || _assoicatedFe.DataContext == null || _assoicatedFe.DataContext.Equals(_fe.DataContext))
                                    return;

                                object _targetData = Utils.CloneObject(_fe.DataContext);

                                //remove the data from the source
                                DependencyObject _oriObj = VisualTreeHelper.GetParent(_fe);
                                int _tryTimes = 10;
                                while (_oriObj != null && _tryTimes > 0) {
                                    if (_oriObj as FrameworkElement != null) {
                                        FrameworkElement _oriFe = _oriObj as FrameworkElement;
                                        if (_oriFe.DataContext.GetType() == dataType) {
                                            IDragable source = _oriFe.DataContext as IDragable;
                                            source.Remove(_fe.DataContext);
                                            break;
                                        }
                                    }
                                    _oriObj = VisualTreeHelper.GetParent(_oriObj);
                                    _tryTimes--;
                                }
                                //IDragable source = e.Data.GetData(dataType) as IDragable;
                                //source.Remove(e.Data.GetData(dataType));

                                //drop the data

                                DependencyObject _targetObj = VisualTreeHelper.GetParent(AssociatedObject);
                                _tryTimes = 10;

                                while (_targetObj != null && _tryTimes > 0) {
                                    if (_targetObj as FrameworkElement != null) {
                                        FrameworkElement _targetFe = _targetObj as FrameworkElement;
                                        if (_targetFe.DataContext.GetType() == dataType) {
                                            IDropable _target = _targetFe.DataContext as IDropable;

                                            if (_assoicatedFe != null && _assoicatedFe.DataContext != null) {
                                                List<object> _objList = new List<object>() {  _assoicatedFe.DataContext, _targetData
                                                };
                                                _target.Drop(_objList);
                                            }
                                            break;
                                        }
                                    }
                                    _targetObj = VisualTreeHelper.GetParent(_targetObj);
                                    _tryTimes--;
                                }
                            }
                        }
                    }
                }
            }
            if (this.adorner != null)
                this.adorner.Remove();

            e.Handled = true;
            return;
        }

        private void AssociatedObject_DragLeave(object sender, DragEventArgs e) {
            if (this.adorner != null)
                this.adorner.Remove();


            IDropable target = this.AssociatedObject.DataContext as IDropable;
            target.DropLeave(this.AssociatedObject);

            e.Handled = true;
        }

        private void AssociatedObject_DragOver(object sender, DragEventArgs e) {
            if (dataType != null) {
                //if item can be dropped
                if (e.Data.GetDataPresent(dataType)) {
                    //give mouse effect
                    this.SetDragDropEffects(e);
                    //draw the dots
                    if (this.adorner != null)
                        this.adorner.Update();
                }
            }
            e.Handled = true;
        }

        private void AssociatedObject_DragEnter(object sender, DragEventArgs e) {
            //if the DataContext implements IDropable, record the data type that can be dropped
            if (this.dataType == null) {
                if (this.AssociatedObject.DataContext != null) {
                    IDropable dropObject = this.AssociatedObject.DataContext as IDropable;
                    if (dropObject != null) {
                        this.dataType = dropObject.DataType;
                    }
                }
            }

            if (this.adorner == null)
                this.adorner = new FrameworkElementAdorner(sender as UIElement);

            IDropable target = this.AssociatedObject.DataContext as IDropable;
            target.DropEnter(this.AssociatedObject);

            e.Handled = true;
        }

        /// <summary>
        /// Provides feedback on if the data can be dropped
        /// </summary>
        /// <param name="e"></param>
        private void SetDragDropEffects(DragEventArgs e) {
            e.Effects = DragDropEffects.None;  //default to None

            //if the data type can be dropped
            if (e.Data.GetDataPresent(dataType)) {
                e.Effects = DragDropEffects.Move;
            }
        }
    }
}