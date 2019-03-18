using Microstar.Navigator.MvvmSharp;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using System.Windows;
using System.Windows.Interactivity;

namespace RollsMary.Share.CRM.Helper {
    public class CallMethodAction : TriggerAction<DependencyObject> {
        private List<MethodDescriptor> methodDescriptors = new List<MethodDescriptor>();

        public static readonly DependencyProperty MethodNameProperty = DependencyProperty.Register("MethodName", typeof(string), typeof(CallMethodAction), new PropertyMetadata((sender, e) => (sender as CallMethodAction).UpdateMethodInfo()));
        public string MethodName {
            get { return (string)this.GetValue(MethodNameProperty); }
            set { this.SetValue(MethodNameProperty, value); }
        }

        public static readonly DependencyProperty TargetObjectProperty = DependencyProperty.Register("TargetObject", typeof(object), typeof(CallMethodAction), new PropertyMetadata((sender, e) => (sender as CallMethodAction).UpdateMethodInfo()));
        public object TargetObject {
            get { return this.GetValue(TargetObjectProperty); }
            set { this.SetValue(TargetObjectProperty, value); }
        }

        public static readonly DependencyProperty ParameterProperty = DependencyProperty.Register("Parameter", typeof(object), typeof(CallMethodAction), new PropertyMetadata((sender, e) => { }));
        public object Parameter {
            get { return this.GetValue(ParameterProperty); }
            set { this.SetValue(ParameterProperty, value); }
        }

        protected override void Invoke(object parameter) {
            if (this.AssociatedObject != null) {
                parameter = this.Parameter;

                MethodDescriptor method = this.FindBestMethod(parameter);
                if (method != null) {
                    if (!method.HasParams)
                        method.MethodInfo.Invoke(this.TargetObject ?? this.AssociatedObject, null);
                    else if (method.ParameterCount == 1) {
                        Parameter param = parameter as Parameter;
                        method.MethodInfo.Invoke(this.TargetObject ?? this.AssociatedObject, param == null ? new object[] { this.Parameter } : new object[] { param.Value });
                    } else {
                        ParameterCollection @params = this.Parameter as ParameterCollection;
                        if (@params != null) {
                            // 泛型方法
                            if (method.MethodInfo.IsGenericMethod) {
                                var _paramTypes = method.MethodInfo.GetParameters().Select(item => item.ParameterType).ToArray();
                                var _genricTypeLst = new List<Type>();

                                for (int i = 0; i < _paramTypes.Length; i++) {
                                    if (_paramTypes[i].IsGenericParameter) {
                                        _genricTypeLst.Add(@params[i].Value.GetType());
                                    }
                                }

                                var _method = method.MethodInfo.MakeGenericMethod(_genricTypeLst.ToArray());
                                method = new MethodDescriptor(_method, _method.GetParameters());
                            }

                            method.MethodInfo.Invoke(this.TargetObject ?? this.AssociatedObject, @params.Values.ToArray());
                        }
                    }
                } else {
                    string message = null;
                    ParameterCollection @params = this.Parameter as ParameterCollection;
                    if (@params != null) {
                        var v = @params[0].Value.GetType();
                        message = string.Format("There is no such method name \"{0}\" with parameter type of \"ParameterCollection\"", this.MethodName);
                        if (@params.Count > 0)
                            message += "or parameters list like (" + string.Join(",", @params.Select(p => string.Format("{0} {1}", p.Value.GetType().FullName, p.Key)).ToArray()) + ")";
                        message += ".";
                    } else
                        message = string.Format("There is no such method name \"{0}\".", this.MethodName);

                    throw new Exception(message);
                }
            }
        }

        protected override void OnAttached() {
            base.OnAttached();
            this.UpdateMethodInfo();
        }

        protected override void OnDetaching() {
            this.methodDescriptors.Clear();
            base.OnDetaching();
        }

        private void UpdateMethodInfo() {
            this.methodDescriptors.Clear();
            if (this.TargetObject != null && !string.IsNullOrWhiteSpace(this.MethodName)) {
                MethodInfo[] methods = this.TargetObject.GetType().GetMethods(BindingFlags.Public | BindingFlags.Instance);

                foreach (MethodInfo method in methods.Where(method => this.IsMethodValid(method))) {
                    this.methodDescriptors.Add(new MethodDescriptor(method, method.GetParameters()));
                }
            }
        }

        private bool IsMethodValid(MethodInfo method) {
            return string.Equals(method.Name, this.MethodName, StringComparison.Ordinal) && method.ReflectedType != typeof(void);
        }

        private MethodDescriptor FindBestMethod(object parameter) {
            MethodDescriptor md;
            //如果参数为空，则查找无参函数或只有一个引用参数的函数
            if (parameter == null) {
                md = this.methodDescriptors.FirstOrDefault(method => !method.HasParams || (method.ParameterCount == 1 && !method.Parameters[0].ParameterType.IsValueType));
            }
            //参数不为空
            else {
                //查找只有一个参数的函数
                md = this.methodDescriptors.FirstOrDefault(method => method.HasParams && method.ParameterCount == 1 && method.Parameters[0].ParameterType.IsAssignableFrom(parameter.GetType()));

                if (md == null) {
                    ParameterCollection @params = parameter as ParameterCollection;
                    if (@params != null)
                        md = this.methodDescriptors.FirstOrDefault(method => IsMethodParameterMatch(method, @params));
                    else {
                        Parameter param = parameter as Parameter;
                        if (param != null)
                            md = this.methodDescriptors.FirstOrDefault(method => method.HasParams && method.ParameterCount == 1 //单参数
                            && ((param.Value == null && !method.Parameters[0].ParameterType.IsValueType && !method.Parameters[0].ParameterType.IsAssignableFrom(typeof(ParameterCollection))) ////引用类型
                            || (param.Value != null && method.Parameters[0].ParameterType.IsAssignableFrom(param.Value.GetType()))));
                    }
                }
            }

            return md;
        }

        private bool IsMethodParameterMatch(MethodDescriptor method, ParameterCollection @params) {
            bool isValid = false;

            if (method.HasParams && method.ParameterCount == @params.Count) {
                // 泛型方法
                if (method.MethodInfo.IsGenericMethod) {
                    var _paramTypes = method.MethodInfo.GetParameters().Select(item => item.ParameterType).ToArray();
                    var _genricTypeLst = new List<Type>();

                    for (int i = 0; i < _paramTypes.Length; i++) {
                        if (_paramTypes[i].IsGenericParameter) {
                            _genricTypeLst.Add(@params[i].Value.GetType());
                        }
                    }

                    var _method = method.MethodInfo.MakeGenericMethod(_genricTypeLst.ToArray());
                    method = new MethodDescriptor(_method, _method.GetParameters());
                }

                isValid = true;
                for (int i = 0; i < @params.Count; i++) {
                    if (((@params[i].Value == null && !method.Parameters[i].ParameterType.IsValueType) //引用类型参数值可以为null
                        || (@params[i].Value != null
                           && (method.Parameters[i].ParameterType.IsAssignableFrom(@params[i].Value.GetType())
                             || method.Parameters[i].ParameterType.IsInstanceOfType(@params[i].Value)
                           )))//匹配非空参数类型
                        && string.Equals(method.Parameters[i].Name, @params[i].Key, StringComparison.InvariantCultureIgnoreCase))//参数名称匹配，不区分大小写
                    {

                    } else {
                        isValid = false;
                        break;
                    }
                }
            }

            return isValid;
        }

        private class MethodDescriptor {
            public bool HasParams => (this.Parameters?.Length ?? 0) > 0;
            public int ParameterCount => this.Parameters?.Length ?? 0;
            public MethodInfo MethodInfo { get; }
            public ParameterInfo[] Parameters { get; }

            public MethodDescriptor(MethodInfo methodInfo, ParameterInfo[] methodParams) {
                this.MethodInfo = methodInfo;
                this.Parameters = methodParams;
            }
        }
    }
}
