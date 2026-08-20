---
status: accepted
---

# Ghost-flight session insert

When a button is tapped in the normal workflow, we animate a ghost copy from the button into the positions area instead of just fading a list item in place. The ghost lifts off, shrinks slightly, and lands near the top of the newest-first session list over roughly 0.8 seconds. The real entry is committed partway through the motion so the overlay and the list update feel like one continuous action.

This gives the workflow a more tactile, professional feel and reinforces that the newest position belongs at the top of the session. The tradeoff is a bit more overlay and animation state, but that is acceptable for this app because speed and feedback matter more than implementation simplicity here.
