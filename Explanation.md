# Bug Fix Explanation

## 1. What was the bug?

When `oauth2_token` was a plain dictionary (e.g. `{"access_token": "stale", "expires_at": 0}`),  
the `request()` method did **not refresh** the token and used the stale `"access_token"` value,  
resulting in an incorrect `Authorization: Bearer stale` header instead of the expected `Bearer fresh-token`.

## 2. Why did it happen?

The refresh condition only triggered when:
- `oauth2_token` was `None`, or
- `oauth2_token` was an `OAuth2Token` instance **and** it was expired.
- 
It ignored dict-shaped tokens entirely, so expired dicts were treated as valid.
## 3. Why does your fix actually solve it?

We added `or isinstance(self.oauth2_token, dict)` to the refresh condition:

```python
if (
    self.oauth2_token is None
    or (isinstance(self.oauth2_token, OAuth2Token) and self.oauth2_token.expired)
    or isinstance(self.oauth2_token, dict)
):
    self.refresh_oauth2()
```

## 4. What’s one realistic case / edge case your tests still don’t cover?

The code and tests do not handle the situation where the dictionary token is malformed and lacks the `"access_token"` key (e.g. `{"expires_at": 123}` or an empty dict `{}`).  
In such a case — especially if refresh logic were modified or bypassed in the future — attempting to access `self.oauth2_token["access_token"]` would raise a `KeyError`.  
This is a realistic production issue when tokens come from external sources like JSON files, databases, or third-party caches.