# Tailscale

`metacpan::system::tailscale` installs Tailscale and runs `tailscaled`. Enable it
by adding it to `classes` in hiera.

It doesn't open any firewall ports, so some connections may go via Tailscale's
relays (`tailscale status` shows `relay`). That's fine for SSH; see the comment
in the class if we ever need to change it.

Puppet does not join boxes to the tailnet. That is a manual step, so that we
don't have to store an auth key which would let whoever got hold of it join.

## Joining a box

`tag:bm` must already be defined in `tagOwners` in the tailnet policy,
and the policy must allow the people who need it to reach port 22 on that tag.

Once Puppet has run on the box:

    sudo tailscale up --advertise-tags=tag:bm --accept-dns=false --netfilter-mode=off

Open the URL it prints, as someone who is allowed to assign the tag. This is
only needed once, unless the box is rebuilt or removed from the tailnet.

Don't leave any of the flags out:

* `--advertise-tags`: the box belongs to the tag, not to whoever joined it, and
  tagged devices don't have key expiry by default. Check that the admin console
  shows "Expiry disabled".
* `--accept-dns=false`: Puppet manages `/etc/resolv.conf`, so the two would
  otherwise keep overwriting each other.
* `--netfilter-mode=off`: otherwise Tailscale adds its own iptables rules, which
  accept all tailnet traffic ahead of Puppet's rules.

## Checking it

    tailscale status
    sudo tailscale debug prefs    # CorpDNS false, NetfilterMode 0
    sudo iptables -S | grep ts-   # should print nothing

Then SSH to the box's tailnet address from another machine. SSH over the public
address should still work too.

## Upgrading

Puppet installs the package but doesn't upgrade it:

    sudo apt-get update && sudo apt-get install --only-upgrade tailscale
