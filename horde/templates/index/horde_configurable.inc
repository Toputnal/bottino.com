<center>
<h3>HORDE - ERROR : HORDE IS CONFIGURABLE !!!</h3>
</center>

<p>
Your Horde installation has been detected as being configurable from the web.
<P>
The only time that your Horde installation should be configurable if
your are wanting to use <A href="setup.php3">setup.php3</a>.
Otherwise your users could run the setup.php3 program themselves.
<P>
    To fix this you can run :
<ul>
   <li>chmod 000 (your horde dir)/setup.php3 (your horde dir)/lib/src/buildlib.php3
</ul>

</p>
