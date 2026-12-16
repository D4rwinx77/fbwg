package Box2D.Dynamics.Joints
{
   import Box2D.Common.Math.b2Mat22;
   import Box2D.Common.Math.b2Math;
   import Box2D.Common.Math.b2Vec2;
   import Box2D.Common.b2Settings;
   import Box2D.Dynamics.b2Body;
   import Box2D.Dynamics.b2TimeStep;
   
   public class b2PrismaticJoint extends b2Joint
   {
      
      public var m_localAnchor1:b2Vec2;
      
      public var m_localAnchor2:b2Vec2;
      
      public var m_localXAxis1:b2Vec2;
      
      public var m_localYAxis1:b2Vec2;
      
      public var m_refAngle:Number;
      
      public var m_linearJacobian:b2Jacobian;
      
      public var m_linearMass:Number;
      
      public var m_force:Number;
      
      public var m_angularMass:Number;
      
      public var m_torque:Number;
      
      public var m_motorJacobian:b2Jacobian;
      
      public var m_motorMass:Number;
      
      public var m_motorForce:Number;
      
      public var m_limitForce:Number;
      
      public var m_limitPositionImpulse:Number;
      
      public var m_lowerTranslation:Number;
      
      public var m_upperTranslation:Number;
      
      public var m_maxMotorForce:Number;
      
      public var m_motorSpeed:Number;
      
      public var m_enableLimit:Boolean;
      
      public var m_enableMotor:Boolean;
      
      public var m_limitState:int;
      
      public function b2PrismaticJoint(param1:b2PrismaticJointDef)
      {
         var _loc2_:b2Mat22 = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         this.m_localAnchor1 = new b2Vec2();
         this.m_localAnchor2 = new b2Vec2();
         this.m_localXAxis1 = new b2Vec2();
         this.m_localYAxis1 = new b2Vec2();
         this.m_linearJacobian = new b2Jacobian();
         this.m_motorJacobian = new b2Jacobian();
         super(param1);
         this.m_localAnchor1.SetV(param1.localAnchor1);
         this.m_localAnchor2.SetV(param1.localAnchor2);
         this.m_localXAxis1.SetV(param1.localAxis1);
         this.m_localYAxis1.x = -this.m_localXAxis1.y;
         this.m_localYAxis1.y = this.m_localXAxis1.x;
         this.m_refAngle = param1.referenceAngle;
         this.m_linearJacobian.SetZero();
         this.m_linearMass = 0;
         this.m_force = 0;
         this.m_angularMass = 0;
         this.m_torque = 0;
         this.m_motorJacobian.SetZero();
         this.m_motorMass = 0;
         this.m_motorForce = 0;
         this.m_limitForce = 0;
         this.m_limitPositionImpulse = 0;
         this.m_lowerTranslation = param1.lowerTranslation;
         this.m_upperTranslation = param1.upperTranslation;
         this.m_maxMotorForce = param1.maxMotorForce;
         this.m_motorSpeed = param1.motorSpeed;
         this.m_enableLimit = param1.enableLimit;
         this.m_enableMotor = param1.enableMotor;
      }
      
      override public function GetAnchor1() : b2Vec2
      {
         return m_body1.GetWorldPoint(this.m_localAnchor1);
      }
      
      override public function GetAnchor2() : b2Vec2
      {
         return m_body2.GetWorldPoint(this.m_localAnchor2);
      }
      
      override public function GetReactionForce() : b2Vec2
      {
         var _loc1_:b2Mat22 = m_body1.m_xf.R;
         var _loc2_:Number = this.m_limitForce * (_loc1_.col1.x * this.m_localXAxis1.x + _loc1_.col2.x * this.m_localXAxis1.y);
         var _loc3_:Number = this.m_limitForce * (_loc1_.col1.y * this.m_localXAxis1.x + _loc1_.col2.y * this.m_localXAxis1.y);
         var _loc4_:Number = this.m_force * (_loc1_.col1.x * this.m_localYAxis1.x + _loc1_.col2.x * this.m_localYAxis1.y);
         var _loc5_:Number = this.m_force * (_loc1_.col1.y * this.m_localYAxis1.x + _loc1_.col2.y * this.m_localYAxis1.y);
         return new b2Vec2(this.m_limitForce * _loc2_ + this.m_force * _loc4_,this.m_limitForce * _loc3_ + this.m_force * _loc5_);
      }
      
      override public function GetReactionTorque() : Number
      {
         return this.m_torque;
      }
      
      public function GetJointTranslation() : Number
      {
         var _loc1_:b2Mat22 = null;
         var _loc2_:b2Body = m_body1;
         var _loc3_:b2Body = m_body2;
         var _loc4_:b2Vec2 = _loc2_.GetWorldPoint(this.m_localAnchor1);
         var _loc5_:b2Vec2 = _loc3_.GetWorldPoint(this.m_localAnchor2);
         var _loc6_:Number = _loc5_.x - _loc4_.x;
         var _loc7_:Number = _loc5_.y - _loc4_.y;
         var _loc8_:b2Vec2 = _loc2_.GetWorldVector(this.m_localXAxis1);
         return _loc8_.x * _loc6_ + _loc8_.y * _loc7_;
      }
      
      public function GetJointSpeed() : Number
      {
         var _loc1_:b2Mat22 = null;
         var _loc2_:b2Body = m_body1;
         var _loc3_:b2Body = m_body2;
         _loc1_ = _loc2_.m_xf.R;
         var _loc4_:Number = this.m_localAnchor1.x - _loc2_.m_sweep.localCenter.x;
         var _loc5_:Number = this.m_localAnchor1.y - _loc2_.m_sweep.localCenter.y;
         var _loc6_:Number = _loc1_.col1.x * _loc4_ + _loc1_.col2.x * _loc5_;
         _loc5_ = _loc1_.col1.y * _loc4_ + _loc1_.col2.y * _loc5_;
         _loc4_ = _loc6_;
         _loc1_ = _loc3_.m_xf.R;
         var _loc7_:Number = this.m_localAnchor2.x - _loc3_.m_sweep.localCenter.x;
         var _loc8_:Number = this.m_localAnchor2.y - _loc3_.m_sweep.localCenter.y;
         _loc6_ = _loc1_.col1.x * _loc7_ + _loc1_.col2.x * _loc8_;
         _loc8_ = _loc1_.col1.y * _loc7_ + _loc1_.col2.y * _loc8_;
         _loc7_ = _loc6_;
         var _loc9_:Number = _loc2_.m_sweep.c.x + _loc4_;
         var _loc10_:Number = _loc2_.m_sweep.c.y + _loc5_;
         var _loc11_:Number = _loc3_.m_sweep.c.x + _loc7_;
         var _loc12_:Number = _loc3_.m_sweep.c.y + _loc8_;
         var _loc13_:Number = _loc11_ - _loc9_;
         var _loc14_:Number = _loc12_ - _loc10_;
         var _loc15_:b2Vec2 = _loc2_.GetWorldVector(this.m_localXAxis1);
         var _loc16_:b2Vec2 = _loc2_.m_linearVelocity;
         var _loc17_:b2Vec2 = _loc3_.m_linearVelocity;
         var _loc18_:Number = _loc2_.m_angularVelocity;
         var _loc19_:Number = _loc3_.m_angularVelocity;
         return _loc13_ * (-_loc18_ * _loc15_.y) + _loc14_ * (_loc18_ * _loc15_.x) + (_loc15_.x * (_loc17_.x + -_loc19_ * _loc8_ - _loc16_.x - -_loc18_ * _loc5_) + _loc15_.y * (_loc17_.y + _loc19_ * _loc7_ - _loc16_.y - _loc18_ * _loc4_));
      }
      
      public function IsLimitEnabled() : Boolean
      {
         return this.m_enableLimit;
      }
      
      public function EnableLimit(param1:Boolean) : void
      {
         this.m_enableLimit = param1;
      }
      
      public function GetLowerLimit() : Number
      {
         return this.m_lowerTranslation;
      }
      
      public function GetUpperLimit() : Number
      {
         return this.m_upperTranslation;
      }
      
      public function SetLimits(param1:Number, param2:Number) : void
      {
         this.m_lowerTranslation = param1;
         this.m_upperTranslation = param2;
      }
      
      public function IsMotorEnabled() : Boolean
      {
         return this.m_enableMotor;
      }
      
      public function EnableMotor(param1:Boolean) : void
      {
         this.m_enableMotor = param1;
      }
      
      public function SetMotorSpeed(param1:Number) : void
      {
         this.m_motorSpeed = param1;
      }
      
      public function GetMotorSpeed() : Number
      {
         return this.m_motorSpeed;
      }
      
      public function SetMaxMotorForce(param1:Number) : void
      {
         this.m_maxMotorForce = param1;
      }
      
      public function GetMotorForce() : Number
      {
         return this.m_motorForce;
      }
      
      override public function InitVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc14_:Number = NaN;
         var _loc2_:b2Mat22 = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         _loc14_ = NaN;
         var _loc15_:b2Body = m_body1;
         var _loc16_:b2Body = m_body2;
         _loc2_ = _loc15_.m_xf.R;
         var _loc17_:Number = this.m_localAnchor1.x - _loc15_.m_sweep.localCenter.x;
         var _loc18_:Number = this.m_localAnchor1.y - _loc15_.m_sweep.localCenter.y;
         _loc3_ = _loc2_.col1.x * _loc17_ + _loc2_.col2.x * _loc18_;
         _loc18_ = _loc2_.col1.y * _loc17_ + _loc2_.col2.y * _loc18_;
         _loc17_ = _loc3_;
         _loc2_ = _loc16_.m_xf.R;
         var _loc19_:Number = this.m_localAnchor2.x - _loc16_.m_sweep.localCenter.x;
         var _loc20_:Number = this.m_localAnchor2.y - _loc16_.m_sweep.localCenter.y;
         _loc3_ = _loc2_.col1.x * _loc19_ + _loc2_.col2.x * _loc20_;
         _loc20_ = _loc2_.col1.y * _loc19_ + _loc2_.col2.y * _loc20_;
         _loc19_ = _loc3_;
         var _loc21_:Number = _loc15_.m_invMass;
         var _loc22_:Number = _loc16_.m_invMass;
         var _loc23_:Number = _loc15_.m_invI;
         var _loc24_:Number = _loc16_.m_invI;
         _loc2_ = _loc15_.m_xf.R;
         var _loc25_:Number = _loc2_.col1.x * this.m_localYAxis1.x + _loc2_.col2.x * this.m_localYAxis1.y;
         var _loc26_:Number = _loc2_.col1.y * this.m_localYAxis1.x + _loc2_.col2.y * this.m_localYAxis1.y;
         var _loc27_:Number = _loc16_.m_sweep.c.x + _loc19_ - _loc15_.m_sweep.c.x;
         var _loc28_:Number = _loc16_.m_sweep.c.y + _loc20_ - _loc15_.m_sweep.c.y;
         this.m_linearJacobian.linear1.x = -_loc25_;
         this.m_linearJacobian.linear1.y = -_loc26_;
         this.m_linearJacobian.linear2.x = _loc25_;
         this.m_linearJacobian.linear2.y = _loc26_;
         this.m_linearJacobian.angular1 = -(_loc27_ * _loc26_ - _loc28_ * _loc25_);
         this.m_linearJacobian.angular2 = _loc19_ * _loc26_ - _loc20_ * _loc25_;
         this.m_linearMass = _loc21_ + _loc23_ * this.m_linearJacobian.angular1 * this.m_linearJacobian.angular1 + _loc22_ + _loc24_ * this.m_linearJacobian.angular2 * this.m_linearJacobian.angular2;
         this.m_linearMass = 1 / this.m_linearMass;
         this.m_angularMass = _loc23_ + _loc24_;
         if(this.m_angularMass > Number.MIN_VALUE)
         {
            this.m_angularMass = 1 / this.m_angularMass;
         }
         if(this.m_enableLimit || this.m_enableMotor)
         {
            _loc2_ = _loc15_.m_xf.R;
            _loc4_ = _loc2_.col1.x * this.m_localXAxis1.x + _loc2_.col2.x * this.m_localXAxis1.y;
            _loc5_ = _loc2_.col1.y * this.m_localXAxis1.x + _loc2_.col2.y * this.m_localXAxis1.y;
            this.m_motorJacobian.linear1.x = -_loc4_;
            this.m_motorJacobian.linear1.y = -_loc5_;
            this.m_motorJacobian.linear2.x = _loc4_;
            this.m_motorJacobian.linear2.y = _loc5_;
            this.m_motorJacobian.angular1 = -(_loc27_ * _loc5_ - _loc28_ * _loc4_);
            this.m_motorJacobian.angular2 = _loc19_ * _loc5_ - _loc20_ * _loc4_;
            this.m_motorMass = _loc21_ + _loc23_ * this.m_motorJacobian.angular1 * this.m_motorJacobian.angular1 + _loc22_ + _loc24_ * this.m_motorJacobian.angular2 * this.m_motorJacobian.angular2;
            this.m_motorMass = 1 / this.m_motorMass;
            if(this.m_enableLimit)
            {
               _loc6_ = _loc27_ - _loc17_;
               _loc7_ = _loc28_ - _loc18_;
               _loc8_ = _loc4_ * _loc6_ + _loc5_ * _loc7_;
               if(b2Math.b2Abs(this.m_upperTranslation - this.m_lowerTranslation) < 2 * b2Settings.b2_linearSlop)
               {
                  this.m_limitState = e_equalLimits;
               }
               else if(_loc8_ <= this.m_lowerTranslation)
               {
                  if(this.m_limitState != e_atLowerLimit)
                  {
                     this.m_limitForce = 0;
                  }
                  this.m_limitState = e_atLowerLimit;
               }
               else if(_loc8_ >= this.m_upperTranslation)
               {
                  if(this.m_limitState != e_atUpperLimit)
                  {
                     this.m_limitForce = 0;
                  }
                  this.m_limitState = e_atUpperLimit;
               }
               else
               {
                  this.m_limitState = e_inactiveLimit;
                  this.m_limitForce = 0;
               }
            }
         }
         if(this.m_enableMotor == false)
         {
            this.m_motorForce = 0;
         }
         if(this.m_enableLimit == false)
         {
            this.m_limitForce = 0;
         }
         if(param1.warmStarting)
         {
            _loc9_ = param1.dt * (this.m_force * this.m_linearJacobian.linear1.x + (this.m_motorForce + this.m_limitForce) * this.m_motorJacobian.linear1.x);
            _loc10_ = param1.dt * (this.m_force * this.m_linearJacobian.linear1.y + (this.m_motorForce + this.m_limitForce) * this.m_motorJacobian.linear1.y);
            _loc11_ = param1.dt * (this.m_force * this.m_linearJacobian.linear2.x + (this.m_motorForce + this.m_limitForce) * this.m_motorJacobian.linear2.x);
            _loc12_ = param1.dt * (this.m_force * this.m_linearJacobian.linear2.y + (this.m_motorForce + this.m_limitForce) * this.m_motorJacobian.linear2.y);
            _loc13_ = param1.dt * (this.m_force * this.m_linearJacobian.angular1 - this.m_torque + (this.m_motorForce + this.m_limitForce) * this.m_motorJacobian.angular1);
            _loc14_ = param1.dt * (this.m_force * this.m_linearJacobian.angular2 + this.m_torque + (this.m_motorForce + this.m_limitForce) * this.m_motorJacobian.angular2);
            _loc15_.m_linearVelocity.x += _loc21_ * _loc9_;
            _loc15_.m_linearVelocity.y += _loc21_ * _loc10_;
            _loc15_.m_angularVelocity += _loc23_ * _loc13_;
            _loc16_.m_linearVelocity.x += _loc22_ * _loc11_;
            _loc16_.m_linearVelocity.y += _loc22_ * _loc12_;
            _loc16_.m_angularVelocity += _loc24_ * _loc14_;
         }
         else
         {
            this.m_force = 0;
            this.m_torque = 0;
            this.m_limitForce = 0;
            this.m_motorForce = 0;
         }
         this.m_limitPositionImpulse = 0;
      }
      
      override public function SolveVelocityConstraints(param1:b2TimeStep) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:b2Body = m_body1;
         var _loc9_:b2Body = m_body2;
         var _loc10_:Number = _loc8_.m_invMass;
         var _loc11_:Number = _loc9_.m_invMass;
         var _loc12_:Number = _loc8_.m_invI;
         var _loc13_:Number = _loc9_.m_invI;
         var _loc14_:Number = this.m_linearJacobian.Compute(_loc8_.m_linearVelocity,_loc8_.m_angularVelocity,_loc9_.m_linearVelocity,_loc9_.m_angularVelocity);
         var _loc15_:Number = -param1.inv_dt * this.m_linearMass * _loc14_;
         this.m_force += _loc15_;
         var _loc16_:Number = param1.dt * _loc15_;
         _loc8_.m_linearVelocity.x += _loc10_ * _loc16_ * this.m_linearJacobian.linear1.x;
         _loc8_.m_linearVelocity.y += _loc10_ * _loc16_ * this.m_linearJacobian.linear1.y;
         _loc8_.m_angularVelocity += _loc12_ * _loc16_ * this.m_linearJacobian.angular1;
         _loc9_.m_linearVelocity.x += _loc11_ * _loc16_ * this.m_linearJacobian.linear2.x;
         _loc9_.m_linearVelocity.y += _loc11_ * _loc16_ * this.m_linearJacobian.linear2.y;
         _loc9_.m_angularVelocity += _loc13_ * _loc16_ * this.m_linearJacobian.angular2;
         var _loc17_:Number = _loc9_.m_angularVelocity - _loc8_.m_angularVelocity;
         var _loc18_:Number = -param1.inv_dt * this.m_angularMass * _loc17_;
         this.m_torque += _loc18_;
         var _loc19_:Number = param1.dt * _loc18_;
         _loc8_.m_angularVelocity -= _loc12_ * _loc19_;
         _loc9_.m_angularVelocity += _loc13_ * _loc19_;
         if(this.m_enableMotor && this.m_limitState != e_equalLimits)
         {
            _loc3_ = this.m_motorJacobian.Compute(_loc8_.m_linearVelocity,_loc8_.m_angularVelocity,_loc9_.m_linearVelocity,_loc9_.m_angularVelocity) - this.m_motorSpeed;
            _loc4_ = -param1.inv_dt * this.m_motorMass * _loc3_;
            _loc5_ = this.m_motorForce;
            this.m_motorForce = b2Math.b2Clamp(this.m_motorForce + _loc4_,-this.m_maxMotorForce,this.m_maxMotorForce);
            _loc4_ = this.m_motorForce - _loc5_;
            _loc16_ = param1.dt * _loc4_;
            _loc8_.m_linearVelocity.x += _loc10_ * _loc16_ * this.m_motorJacobian.linear1.x;
            _loc8_.m_linearVelocity.y += _loc10_ * _loc16_ * this.m_motorJacobian.linear1.y;
            _loc8_.m_angularVelocity += _loc12_ * _loc16_ * this.m_motorJacobian.angular1;
            _loc9_.m_linearVelocity.x += _loc11_ * _loc16_ * this.m_motorJacobian.linear2.x;
            _loc9_.m_linearVelocity.y += _loc11_ * _loc16_ * this.m_motorJacobian.linear2.y;
            _loc9_.m_angularVelocity += _loc13_ * _loc16_ * this.m_motorJacobian.angular2;
         }
         if(this.m_enableLimit && this.m_limitState != e_inactiveLimit)
         {
            _loc6_ = this.m_motorJacobian.Compute(_loc8_.m_linearVelocity,_loc8_.m_angularVelocity,_loc9_.m_linearVelocity,_loc9_.m_angularVelocity);
            _loc7_ = -param1.inv_dt * this.m_motorMass * _loc6_;
            if(this.m_limitState == e_equalLimits)
            {
               this.m_limitForce += _loc7_;
            }
            else if(this.m_limitState == e_atLowerLimit)
            {
               _loc2_ = this.m_limitForce;
               this.m_limitForce = b2Math.b2Max(this.m_limitForce + _loc7_,0);
               _loc7_ = this.m_limitForce - _loc2_;
            }
            else if(this.m_limitState == e_atUpperLimit)
            {
               _loc2_ = this.m_limitForce;
               this.m_limitForce = b2Math.b2Min(this.m_limitForce + _loc7_,0);
               _loc7_ = this.m_limitForce - _loc2_;
            }
            _loc16_ = param1.dt * _loc7_;
            _loc8_.m_linearVelocity.x += _loc10_ * _loc16_ * this.m_motorJacobian.linear1.x;
            _loc8_.m_linearVelocity.y += _loc10_ * _loc16_ * this.m_motorJacobian.linear1.y;
            _loc8_.m_angularVelocity += _loc12_ * _loc16_ * this.m_motorJacobian.angular1;
            _loc9_.m_linearVelocity.x += _loc11_ * _loc16_ * this.m_motorJacobian.linear2.x;
            _loc9_.m_linearVelocity.y += _loc11_ * _loc16_ * this.m_motorJacobian.linear2.y;
            _loc9_.m_angularVelocity += _loc13_ * _loc16_ * this.m_motorJacobian.angular2;
         }
      }
      
      override public function SolvePositionConstraints() : Boolean
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:b2Mat22 = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc9_:b2Body = m_body1;
         var _loc10_:b2Body = m_body2;
         var _loc11_:Number = _loc9_.m_invMass;
         var _loc12_:Number = _loc10_.m_invMass;
         var _loc13_:Number = _loc9_.m_invI;
         var _loc14_:Number = _loc10_.m_invI;
         _loc3_ = _loc9_.m_xf.R;
         var _loc15_:Number = this.m_localAnchor1.x - _loc9_.m_sweep.localCenter.x;
         var _loc16_:Number = this.m_localAnchor1.y - _loc9_.m_sweep.localCenter.y;
         _loc4_ = _loc3_.col1.x * _loc15_ + _loc3_.col2.x * _loc16_;
         _loc16_ = _loc3_.col1.y * _loc15_ + _loc3_.col2.y * _loc16_;
         _loc15_ = _loc4_;
         _loc3_ = _loc10_.m_xf.R;
         var _loc17_:Number = this.m_localAnchor2.x - _loc10_.m_sweep.localCenter.x;
         var _loc18_:Number = this.m_localAnchor2.y - _loc10_.m_sweep.localCenter.y;
         _loc4_ = _loc3_.col1.x * _loc17_ + _loc3_.col2.x * _loc18_;
         _loc18_ = _loc3_.col1.y * _loc17_ + _loc3_.col2.y * _loc18_;
         _loc17_ = _loc4_;
         var _loc19_:Number = _loc9_.m_sweep.c.x + _loc15_;
         var _loc20_:Number = _loc9_.m_sweep.c.y + _loc16_;
         var _loc21_:Number = _loc10_.m_sweep.c.x + _loc17_;
         var _loc22_:Number = _loc10_.m_sweep.c.y + _loc18_;
         var _loc23_:Number = _loc21_ - _loc19_;
         var _loc24_:Number = _loc22_ - _loc20_;
         _loc3_ = _loc9_.m_xf.R;
         var _loc25_:Number = _loc3_.col1.x * this.m_localYAxis1.x + _loc3_.col2.x * this.m_localYAxis1.y;
         var _loc26_:Number = _loc3_.col1.y * this.m_localYAxis1.x + _loc3_.col2.y * this.m_localYAxis1.y;
         var _loc27_:Number = _loc25_ * _loc23_ + _loc26_ * _loc24_;
         _loc27_ = b2Math.b2Clamp(_loc27_,-b2Settings.b2_maxLinearCorrection,b2Settings.b2_maxLinearCorrection);
         var _loc28_:Number = -this.m_linearMass * _loc27_;
         _loc9_.m_sweep.c.x += _loc11_ * _loc28_ * this.m_linearJacobian.linear1.x;
         _loc9_.m_sweep.c.y += _loc11_ * _loc28_ * this.m_linearJacobian.linear1.y;
         _loc9_.m_sweep.a += _loc13_ * _loc28_ * this.m_linearJacobian.angular1;
         _loc10_.m_sweep.c.x += _loc12_ * _loc28_ * this.m_linearJacobian.linear2.x;
         _loc10_.m_sweep.c.y += _loc12_ * _loc28_ * this.m_linearJacobian.linear2.y;
         _loc10_.m_sweep.a += _loc14_ * _loc28_ * this.m_linearJacobian.angular2;
         var _loc29_:Number = b2Math.b2Abs(_loc27_);
         var _loc30_:Number = _loc10_.m_sweep.a - _loc9_.m_sweep.a - this.m_refAngle;
         _loc30_ = b2Math.b2Clamp(_loc30_,-b2Settings.b2_maxAngularCorrection,b2Settings.b2_maxAngularCorrection);
         var _loc31_:Number = -this.m_angularMass * _loc30_;
         _loc9_.m_sweep.a -= _loc9_.m_invI * _loc31_;
         _loc10_.m_sweep.a += _loc10_.m_invI * _loc31_;
         _loc9_.SynchronizeTransform();
         _loc10_.SynchronizeTransform();
         var _loc32_:Number = b2Math.b2Abs(_loc30_);
         if(this.m_enableLimit && this.m_limitState != e_inactiveLimit)
         {
            _loc3_ = _loc9_.m_xf.R;
            _loc15_ = this.m_localAnchor1.x - _loc9_.m_sweep.localCenter.x;
            _loc16_ = this.m_localAnchor1.y - _loc9_.m_sweep.localCenter.y;
            _loc4_ = _loc3_.col1.x * _loc15_ + _loc3_.col2.x * _loc16_;
            _loc16_ = _loc3_.col1.y * _loc15_ + _loc3_.col2.y * _loc16_;
            _loc15_ = _loc4_;
            _loc3_ = _loc10_.m_xf.R;
            _loc17_ = this.m_localAnchor2.x - _loc10_.m_sweep.localCenter.x;
            _loc18_ = this.m_localAnchor2.y - _loc10_.m_sweep.localCenter.y;
            _loc4_ = _loc3_.col1.x * _loc17_ + _loc3_.col2.x * _loc18_;
            _loc18_ = _loc3_.col1.y * _loc17_ + _loc3_.col2.y * _loc18_;
            _loc17_ = _loc4_;
            _loc19_ = _loc9_.m_sweep.c.x + _loc15_;
            _loc20_ = _loc9_.m_sweep.c.y + _loc16_;
            _loc21_ = _loc10_.m_sweep.c.x + _loc17_;
            _loc22_ = _loc10_.m_sweep.c.y + _loc18_;
            _loc23_ = _loc21_ - _loc19_;
            _loc24_ = _loc22_ - _loc20_;
            _loc3_ = _loc9_.m_xf.R;
            _loc5_ = _loc3_.col1.x * this.m_localXAxis1.x + _loc3_.col2.x * this.m_localXAxis1.y;
            _loc6_ = _loc3_.col1.y * this.m_localXAxis1.x + _loc3_.col2.y * this.m_localXAxis1.y;
            _loc7_ = _loc5_ * _loc23_ + _loc6_ * _loc24_;
            _loc8_ = 0;
            if(this.m_limitState == e_equalLimits)
            {
               _loc1_ = b2Math.b2Clamp(_loc7_,-b2Settings.b2_maxLinearCorrection,b2Settings.b2_maxLinearCorrection);
               _loc8_ = -this.m_motorMass * _loc1_;
               _loc29_ = b2Math.b2Max(_loc29_,b2Math.b2Abs(_loc30_));
            }
            else if(this.m_limitState == e_atLowerLimit)
            {
               _loc1_ = _loc7_ - this.m_lowerTranslation;
               _loc29_ = b2Math.b2Max(_loc29_,-_loc1_);
               _loc1_ = b2Math.b2Clamp(_loc1_ + b2Settings.b2_linearSlop,-b2Settings.b2_maxLinearCorrection,0);
               _loc8_ = -this.m_motorMass * _loc1_;
               _loc2_ = this.m_limitPositionImpulse;
               this.m_limitPositionImpulse = b2Math.b2Max(this.m_limitPositionImpulse + _loc8_,0);
               _loc8_ = this.m_limitPositionImpulse - _loc2_;
            }
            else if(this.m_limitState == e_atUpperLimit)
            {
               _loc1_ = _loc7_ - this.m_upperTranslation;
               _loc29_ = b2Math.b2Max(_loc29_,_loc1_);
               _loc1_ = b2Math.b2Clamp(_loc1_ - b2Settings.b2_linearSlop,0,b2Settings.b2_maxLinearCorrection);
               _loc8_ = -this.m_motorMass * _loc1_;
               _loc2_ = this.m_limitPositionImpulse;
               this.m_limitPositionImpulse = b2Math.b2Min(this.m_limitPositionImpulse + _loc8_,0);
               _loc8_ = this.m_limitPositionImpulse - _loc2_;
            }
            _loc9_.m_sweep.c.x += _loc11_ * _loc8_ * this.m_motorJacobian.linear1.x;
            _loc9_.m_sweep.c.y += _loc11_ * _loc8_ * this.m_motorJacobian.linear1.y;
            _loc9_.m_sweep.a += _loc13_ * _loc8_ * this.m_motorJacobian.angular1;
            _loc10_.m_sweep.c.x += _loc12_ * _loc8_ * this.m_motorJacobian.linear2.x;
            _loc10_.m_sweep.c.y += _loc12_ * _loc8_ * this.m_motorJacobian.linear2.y;
            _loc10_.m_sweep.a += _loc14_ * _loc8_ * this.m_motorJacobian.angular2;
            _loc9_.SynchronizeTransform();
            _loc10_.SynchronizeTransform();
         }
         return _loc29_ <= b2Settings.b2_linearSlop && _loc32_ <= b2Settings.b2_angularSlop;
      }
   }
}

