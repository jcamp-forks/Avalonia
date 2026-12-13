using System;
using System.Runtime.InteropServices;
using Avalonia;
using Avalonia.Controls;
using Avalonia.Threading;

internal static class Program
{
    [DllImport("PeerLifetime")]
    private static extern int QueryPeerTree(IntPtr window);

    [STAThread]
    private static void Main()
    {
        AppBuilder.Configure<Application>().UseAvaloniaNative().UseSkia().UseHarfBuzz().SetupWithoutStarting();
        var window = new Window { Width = 200, Height = 100, ShowActivated = false };
        try
        {
            window.Show();
            var handle = window.TryGetPlatformHandle();
            if (handle?.HandleDescriptor != "NSWindow")
                throw new InvalidOperationException("Expected a native macOS window.");
            var button = new Button { Content = "Accessibility probe" };
            Avalonia.Automation.AutomationProperties.SetAutomationId(button, "peer-lifetime-probe");
            for (var i = 0; i < 8; i++)
            {
                window.Content = button;
                window.UpdateLayout();
                Dispatcher.UIThread.RunJobs();
                if (QueryPeerTree(handle.Handle) < 1 || QueryPeerTree(handle.Handle) < 1)
                    throw new InvalidOperationException("Expected a child with a live accessibility parent.");
                window.Content = null;
                window.UpdateLayout();
                Dispatcher.UIThread.RunJobs();
                if (QueryPeerTree(handle.Handle) != 0)
                    throw new InvalidOperationException("Detached button is still in the accessibility tree.");
                GC.Collect();
                GC.WaitForPendingFinalizers();
                Dispatcher.UIThread.RunJobs();
            }
        }
        finally { window.Close(); }
    }
}
