using System;
using System.IO;
using System.IO.Compression;
using System.Linq;

internal static class UnzipCompat
{
    private static int Main(string[] args)
    {
        try
        {
            if (args.Length == 2 && args[0] == "-Z1")
            {
                using (ZipArchive archive = ZipFile.OpenRead(args[1]))
                {
                    foreach (ZipArchiveEntry entry in archive.Entries)
                    {
                        Console.Out.WriteLine(entry.FullName);
                    }
                }
                return 0;
            }

            if (args.Length == 3 && args[0] == "-p")
            {
                using (ZipArchive archive = ZipFile.OpenRead(args[1]))
                {
                    ZipArchiveEntry entry = archive.Entries.FirstOrDefault(
                        candidate => candidate.FullName == args[2]
                    );
                    if (entry == null)
                    {
                        Console.Error.WriteLine("ZIP entry not found: " + args[2]);
                        return 11;
                    }

                    using (Stream input = entry.Open())
                    using (Stream output = Console.OpenStandardOutput())
                    {
                        input.CopyTo(output);
                    }
                }
                return 0;
            }

            Console.Error.WriteLine("Supported syntax: unzip -Z1 archive | unzip -p archive entry");
            return 2;
        }
        catch (Exception error)
        {
            Console.Error.WriteLine(error.Message);
            return 1;
        }
    }
}
