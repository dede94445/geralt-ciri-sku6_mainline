
<h1>Toolkit for building kernel</h1>

<h2>Prerequisites</h2>

<p>
Install Docker in an AArch64 device having wayland as compositor.

Note: the scripts were tested in chromeos crostini environment
</p>

<h2>Build instructions</h2>

<p>Clone this branch and run the following command:</p>

<pre>
docker compose --file=kernel_buildkit.yaml up
</pre>
